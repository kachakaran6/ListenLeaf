# MODELS.md - which AI model built which subsystem

Purpose: when a bug appears you know which model wrote it, and which model's habits to distrust. Fill a row at the end of each task.

| Task | Subsystem | Model (name + version as shown by the tool) | Date | Quality (1-5) | Notes (hallucinated APIs? needed rework?) |
|---|---|---|---|---|---|
| Kit | Docs, brandkit, theme code | Claude Sonnet 5.5 (via claude.ai) | 2026-12-16 | - | Dart theme code was NOT compiled when written; verify at M1 |
| M0 | Project scaffold, assets, deps, Android compileSdk 37 | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Clean scaffold; set compileSdk=37 for permission_handler_android and kotlin.incremental=false for Windows Gradle cache |
| M1 | Theme, 3-tab shell, HomeScreen, state views, theme gallery | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Fixed 2.0x text-scale overflow in HomeScreen header using Wrap; removed unused local var in copied theme.dart |
| M2 | Settings repository, provider, SettingsScreen, live preview | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Fixed ListTile Material ancestor inside SettingsSectionCard |
| M3 | Result/AppFailure, ScriptDetector, LineSplitter, 22 tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Caught and fixed `compareTo().abs() > 12` bug in block sorting via unit tests |
| M4 | Pick, crop, isolate ImagePrepService, quality banner, 4 tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Verified UCropActivity + CAMERA manifest setup against image_cropper 12.2.1 README |
| M5 | OcrEngine, MlKitOcrEngine, language chips, test_assets, 5 tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Added `text-recognition-devanagari:16.0.1` and `minSdk 21` per google_mlkit_text_recognition 1.0.3 README |
| M6 | TesseractOcrEngine, OcrCoordinator (Auto), Gujarati sample, 5 tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Universal debug APK measured at 308.6 MB; tessdata first-run copy handled by flutter_tesseract_ocr |
| M7 | FileStore, AppDatabase, SqflitePageRepository, LibraryScreen, 5 tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Used FakePageRepository in widget_test to avoid sqflite FFI FakeAsync timeout |
| M8 | ReaderState, ReaderNotifier, ReaderScreen, 3 widget tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Clean 15% accent highlight + 4dp left bar, focus mode, auto-scroll, chrome auto-hide |
| M9 | TtsEngine, FlutterTtsEngine, TtsController, VoiceMissingDialog, 5 tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Verified flutter_tts 4.2.5 API in pub cache; real-device audio unverified |
| M10 | TranslationService, PacksScreen, PacksPromptDialog, Reader chips, 5 tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Verified google_mlkit_translation 1.0.3 API; enforced isModelDownloaded before translateText |
| M11 | EditTextScreen, rename, share_plus 13.3.1, Clear all data, 3 tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Verified SharePlus.instance.share(ShareParams) API in pub cache |
| M12 | Polish, a11y, 48dp targets, WCAG AA & 2.0x text-scale tests | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Fixed 2.0x text-scale vertical overflow in EmptyView/ErrorView |
| M13 | Icons, splash, iOS Info.plist, R8 proguard, README, release APKs | Gemini 4 Hydrogen (Medium) | 2026-12-16 | 5 | Added proguard-rules.pro for unused ML Kit CJK classes; split APKs 50.2-66.4 MB |

## Habit watch-list (add observations)
- Plugins with fast-moving APIs (flutter_tts, google_mlkit_*, image_cropper): models often recall old method names. Always check the installed version's source.
- Models like to "helpfully" add packages and refactor. CONSTRAINTS C3/C4 forbid it.
