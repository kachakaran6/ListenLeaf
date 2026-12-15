# ARCHITECTURE.md

App: ListenLeaf - `com.samyukt.listenleaf` - Flutter (Material 3), Android + iOS, offline-only, **no backend**.

## 1. Layers (per feature)
```
presentation/  screens, widgets, Riverpod providers (UI state)
domain/        entities (plain Dart), repository interfaces, use cases (pure Dart, unit-testable)
data/          repository impls + data sources (sqflite, ML Kit, Tesseract, TTS, file system)
```
Dependency direction: presentation -> domain <- data. `domain` imports nothing from Flutter or plugins.

## 2. Folder map
```
lib/
  main.dart                 ProviderScope, app bootstrap, error zone
  app.dart                  MaterialApp.router, theme from settings
  core/
    theme/                  design_tokens.dart, theme.dart   (from brandkit/flutter)
    widgets/                chunky_button.dart, listenleaf_logo.dart, state views (Loading/Empty/Error)
    router/                 app_router.dart (go_router)
    l10n/strings.dart
    utils/                  line_splitter.dart, script_detector.dart, result.dart, haptics.dart
    services/               permission_service.dart, file_store.dart
  features/
    scan/                   pick/capture, crop+rotate, enhance (contrast), quality check, OCR orchestration
    reader/                 reader screen, tts controller, focus mode, view toggle
    translation/            translation service, language pack manager screen
    library/                saved pages list, detail, edit text, rename, favourite, share
    settings/               settings screen, settings repository (shared_preferences)
test/
assets/{brand,fonts,tessdata,icons?}
```

## 3. Key components
| Component | Responsibility | Plugin |
|---|---|---|
| `ImagePrepService` | crop/rotate result -> auto-contrast -> blur/dark score; runs in an isolate (`compute`) | image_cropper, image |
| `OcrEngine` (interface) | `Future<OcrResult> recognize(File, PageLanguage)` | |
| `MlKitOcrEngine` | Latin + Devanagari scripts | google_mlkit_text_recognition |
| `TesseractOcrEngine` | Gujarati (and fallback for hard pages) with guj+eng+hin | flutter_tesseract_ocr |
| `OcrCoordinator` | picks engine from language choice; Auto = script heuristic (see DECISIONS D6) | |
| `LineSplitter` | OCR blocks/lines -> ordered `List<TextLine>`; trims, drops noise, merges hyphen breaks, splits long lines on sentence punctuation (. ? ! । ॥ ;) | pure Dart |
| `TtsController` | state machine idle/playing/paused/waitingGap; line index; speed, pitch, gap; offline-voice check | flutter_tts |
| `TranslationService` | translate line list; model download/delete/status | google_mlkit_translation |
| `PageRepository` | CRUD pages in sqflite; images in app documents dir | sqflite, path_provider |
| `SettingsRepository` | preferences | shared_preferences |

## 4. Database (sqflite, version 1, file `listenleaf.db`)
```sql
CREATE TABLE pages (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  title         TEXT    NOT NULL,
  created_at    INTEGER NOT NULL,      -- epoch ms
  updated_at    INTEGER NOT NULL,
  language      TEXT    NOT NULL,      -- 'en' | 'hi' | 'gu'
  is_favorite   INTEGER NOT NULL DEFAULT 0,
  image_path    TEXT    NOT NULL,      -- relative to documents dir
  thumb_path    TEXT    NOT NULL,
  text          TEXT    NOT NULL,      -- full text; lines are re-derived by LineSplitter (one line per \n)
  edited        INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX idx_pages_created ON pages(created_at DESC);
CREATE INDEX idx_pages_fav ON pages(is_favorite);
```
Translations are NOT persisted in v1 (computed on demand, offline, fast enough); cache in memory per reader session.
Migrations: `onUpgrade` switch by version; never drop user data silently.

## 5. Settings keys (shared_preferences)
`theme_mode` (system|light|dark) · `accent_id` (indigo|green|teal|amber|rose; default indigo) · `font_size` (double, default 20, range 16-32) · `line_spacing` (1.2-2.2, default 1.6) · `dyslexia_font` (bool) · `default_lang` (auto|en|hi|gu) · `tts_voice_<lang>` (string) · `tts_speed` (0.5-1.5, default 1.0) · `tts_pitch` (0.5-1.5, default 1.0) · `gap_seconds` (0-5, default 0) · `auto_advance` (bool, default true) · `focus_mode` (bool, default true) · `packs_prompt_seen` (bool).

## 6. Routing (go_router)
`/` home · `/scan/review` (crop/enhance) · `/reader/:pageId` (pageId or `draft`) · `/library` · `/library/:id` · `/settings` · `/settings/packs`.
Bottom navigation: Home, Library, Settings (3 items). Reader is full-screen, no bottom bar.

## 7. State (Riverpod, no codegen)
`settingsProvider` (AsyncNotifier) · `themeProvider` (derived) · `scanFlowProvider` (Notifier: image, quality, ocr state) · `readerProvider.family(pageId)` (lines, view mode per line, current index, translation target) · `ttsProvider` (Notifier) · `packsProvider` (AsyncNotifier) · `libraryProvider` (AsyncNotifier with search/filter favourites).
Repositories are injected via providers so tests override them with fakes.

## 8. Platform config (the ONLY native edits allowed)
**Android** (`android/app/src/main/AndroidManifest.xml`, `build.gradle(.kts)`):
- applicationId / namespace `com.samyukt.listenleaf`; label "ListenLeaf"; `android:allowBackup="false"`.
- `<uses-permission android:name="android.permission.CAMERA"/>`, `INTERNET` (model download only). No storage permissions needed (image_picker uses the photo picker; files stay in app dir).
- `<queries>` entry for `android.intent.action.TTS_SERVICE` (needed so flutter_tts can see engines on Android 11+) and for opening TTS settings (`com.android.settings.TTS_SETTINGS`).
- minSdk per plugin READMEs (expect 21-24); verify and record the number in DECISIONS.md. ABI: build with `--split-per-abi` for release; Tesseract native libs inflate APK size - measure and record.
**iOS** (`ios/Runner/Info.plist`, `Podfile`): `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, iOS deployment target per ML Kit pods (expect 15.5+), `CFBundleDisplayName` ListenLeaf, bundle id `com.samyukt.listenleaf`. UNVERIFIED on Windows.

## 9. Error model
Plugins throw -> data layer catches -> returns `Result<T>` (Ok/Err with typed `AppFailure`: PermissionDenied, ImageTooDark, ImageBlurry, OcrFailed, OcrEmpty, VoiceMissing(lang), PackMissing(lang), StorageFailure). UI maps `AppFailure` to friendly copy in `strings.dart`. No raw exception text shown to the user.
