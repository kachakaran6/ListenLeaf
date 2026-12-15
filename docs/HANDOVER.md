# HANDOVER.md - living context (rewrite the "Current state" block at the end of EVERY session)

## Project
ListenLeaf - `com.samyukt.listenleaf` - offline Flutter reading-aloud app. Owner uses Windows. Agent: Antigravity (overnight). Planned project root: `D:\ListenLeaf` (any path is fine; keep it free of spaces).

## Current state  (update me)
- Date/time of last update: 2026-12-16 01:16 IST
- Last completed milestone: M5
- Currently working on: M6
- Build status: `flutter analyze` clean, `flutter test` green (37/37), `flutter build apk --debug` green
- Tests: 37/37 passing (22 text core, 4 image prep, 5 OCR/scan flow, 3 settings repo, 3 widget)
- Branch / last commit: main (M5)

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
