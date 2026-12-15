# HANDOVER.md - living context (rewrite the "Current state" block at the end of EVERY session)

## FINAL REPORT (Overnight Build Complete)
- **What is done:** All 14 milestones (M0 through M13) are implemented, analyzed, tested, and committed with tags `m0-done`..`m13-done` and `v1.0.0-rc1`.
  - `flutter analyze`: 0 issues.
  - `flutter test`: 65/65 tests passing (unit + widget + a11y/WCAG AA contrast + 2.0x text-scale).
  - `flutter build apk --release --split-per-abi`: succeeded.
- **What is blocked:** Nothing blocked.
- **What is NOT VERIFIED (requires manual device / macOS testing):**
  1. **iOS build & runtime:** Configured in `ios/Runner/Info.plist`, icons, and splash, but **NOT VERIFIED** (built on Windows without macOS/Xcode).
  2. **Real-device camera/cropper/OCR:** `MlKitOcrEngine` (English/Hindi) and `TesseractOcrEngine` (Gujarati) on real photos on device `I2011` were not executed in an interactive GUI session.
  3. **Real-device offline TTS & voice packs:** `FlutterTtsEngine` (`en-IN`, `hi-IN`, `gu-IN`), speed mapping, and `VoiceMissingDialog` on `I2011` need manual verification in Airplane Mode.
  4. **Real-device ML Kit translation pack download & airplane-mode translation:** `MlKitTranslationService` model download and offline translation need manual verification on `I2011`.
- **Release APK paths and sizes:**
  - `build\app\outputs\flutter-apk\app-arm64-v8a-release.apk` — **63.0 MB** (for modern phones including `I2011`)
  - `build\app\outputs\flutter-apk\app-armeabi-v7a-release.apk` — **50.2 MB**
  - `build\app\outputs\flutter-apk\app-x86_64-release.apk` — **66.4 MB**
- **How to run it (PowerShell):**
  ```powershell
  flutter run
  ```
- **5 things to test first on your phone:**
  1. **Theme & 3D UI:** Open **Settings**, switch Light/Dark mode and all 5 accent colors, and verify the live preview and 3D `ChunkyButton`s on Home.
  2. **Scan + Quality Check + OCR:** Tap **Scan Page** (or **Upload Image**), crop a book page, test English, Hindi, and Gujarati (and Auto), and verify ordered lines open in **Reader**.
  3. **Offline TTS:** Tap **Play** in Reader, test speed (0.5x–1.5x), pitch, dictation gap (0–5 s), and Focus Mode; if a voice is missing, verify the friendly **Open voice settings** dialog.
  4. **Offline Translation + Airplane Mode:** Open **Settings > Download language packs** on Wi-Fi, download English + Hindi + Gujarati, turn on **Airplane Mode**, and translate + speak a page.
  5. **Library, Edit & Share:** Save a page, edit its text, rename/favorite it, share via system share sheet, and test Delete + Undo.

## Project
ListenLeaf - `com.samyukt.listenleaf` - offline Flutter reading-aloud app. Owner uses Windows. Agent: Antigravity (overnight). Planned project root: `D:\ListenLeaf` (any path is fine; keep it free of spaces).

## Current state  (update me)
- Date/time of last update: 2026-12-16 04:48 IST
- Last completed milestone: M13 (v1.0.0-rc1)
- Currently working on: Complete
- Build status: `flutter analyze` clean, `flutter test` green (65/65), `flutter build apk --release --split-per-abi` green
- Tests: 65/65 passing (22 text core, 4 image prep, 10 OCR/coordinator, 5 library repo, 3 reader UI, 5 TTS controller, 5 translation/packs, 3 edit/share/clear, 3 settings repo, 3 widget, 2 a11y/contrast)
- Branch / last commit: main (v1.0.0-rc1)

## Environment facts (fill in as discovered)
- Flutter version: 3.44.8 (stable)   Dart: 3.12.2   Android SDK/NDK: Android SDK 37.0.0   Java: bundled with Android toolchain
- Test device / emulator: I2011 (3086027538000H5, android-arm64, Android 13 / API 33)
- Tessdata downloaded: yes (eng, hin, guj tessdata_fast)   Fonts fetched: yes (NotoSansDevanagari, NotoSansGujarati, AtkinsonHyperlegible + bundled Poppins, Inter)

## Done
- M0: Scaffolded Flutter project (`com.samyukt.listenleaf`), copied brandkit assets & fonts, fetched tessdata, added approved dependencies, verified debug APK build.
- M1: Copied brandkit theme & widgets, built 3-tab go_router shell, HomeScreen (3D ChunkyButtons, logo, tagline), shared Loading/Empty/Error views, and debug Theme Gallery.
- M2: Implemented AppSettings, PrefsSettingsRepository, Riverpod settings/theme providers, full SettingsScreen with live preview, 5-accent picker, typography/audio sliders, PacksStubScreen, and 3 repository unit tests.
- M3: Implemented Result/AppFailure, ScriptDetector, LineSplitter (block ordering, hyphen-break merging, En/Hi/Gu sentence splitting, wrapping), and 22 unit tests.
- M4: Configured CAMERA permission + UCropActivity, implemented PermissionService, ImageCaptureService, ImagePrepService (isolate auto-contrast + blur/dark scoring), ScanFlowNotifier, ScanReviewScreen, and 4 image prep unit tests.
- M5: Implemented OcrEngine, MlKitOcrEngine (Latin + Devanagari with Android `text-recognition-devanagari:16.0.1` and `minSdk >= 21`), language chips & OCR states in ScanReviewScreen, sample images in `test_assets/`, and 5 unit tests.
- M6: Implemented TesseractOcrEngine (`guj+eng`, `hin+eng`, `eng`), OcrCoordinator with Auto script-fallback heuristic (D6), Gujarati sample image, and 5 unit tests. Note: on-device Gujarati OCR accuracy on real device `I2011` is NOT VERIFIED via automated test (run manually on device).
- M7: Implemented FileStore (320px isolate thumbnails), AppDatabase (sqflite `pages` table), SqflitePageRepository, LibraryNotifier, LibraryScreen (search, favorites, grid/list, rename, delete+undo), Save to Library from scan flow, and 5 repository tests.
- M8: Implemented ReaderState, ReaderNotifier, ReaderScreen (15% accent highlight + 4dp left bar, Focus Mode dimming, auto-center scroll, chrome auto-hide, per-line original/translated toggle), wired `/reader/:pageId` from scan & library, and 3 widget tests.
- M9: Implemented TtsEngine, FlutterTtsEngine (offline voice check, speed/pitch mapping), TtsController (play/pause/prev/next/repeat/auto-advance/gap cancel token, haptic on play/pause), VoiceMissingDialog, Android TTS manifest queries, and 5 unit tests. Note: real-device TTS & voice pack behavior on `I2011` is NOT VERIFIED via automated test.
- M10: Implemented TranslationService, MlKitTranslationService (checks `isModelDownloaded` + D12 English pivot before translating), PacksNotifier, PacksScreen, PacksPromptDialog, Reader language chips + session cache, Android INTERNET + `allowBackup="false"`, and 5 unit/widget tests. Note: real-device ML Kit translation download & airplane-mode playback on `I2011` is NOT VERIFIED via automated test.
- M11: Implemented EditTextScreen (persists edits and re-splits lines), renamePage, SharePlus.instance.share in ReaderScreen, full Clear all data (DB + files + prefs) in SettingsScreen, and 3 tests.
- M12: Audited tokens/motion/tap targets/a11y, made EmptyView/ErrorView scrollable for 2.0x text scale, set 48dp min tap target on Reader per-line toggle, added WCAG AA contrast & multi-screen text-scale tests (65/65 passing).

## In progress
(empty)

## Blocked / needs owner
(empty)

## Known limitations to tell the owner in the final report
- iOS is configured but UNVERIFIED (no macOS in this environment) unless proven otherwise.
- TTS voices and ML Kit translation models depend on the phone; Gujarati offline TTS availability varies (esp. iOS). Not verifiable without a real device.
- OCR accuracy on photos is not guaranteed; quality warnings are heuristics.

## Next steps
Start with docs/ROADMAP.md M0.
