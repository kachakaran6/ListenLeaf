# HANDOVER.md - living context (rewrite the "Current state" block at the end of EVERY session)

## Project
ListenLeaf - `com.samyukt.listenleaf` - offline Flutter reading-aloud app. Owner uses Windows. Agent: Antigravity (overnight). Planned project root: `D:\ListenLeaf` (any path is fine; keep it free of spaces).

## Current state  (update me)
- Date/time of last update: 2026-12-16 01:00 IST
- Last completed milestone: M0
- Currently working on: M1
- Build status: `flutter analyze` clean, `flutter test` green (1/1), `flutter build apk --debug` green
- Tests: 1/1 passing
- Branch / last commit: main (M0)

## Environment facts (fill in as discovered)
- Flutter version: 3.44.8 (stable)   Dart: 3.12.2   Android SDK/NDK: Android SDK 37.0.0   Java: bundled with Android toolchain
- Test device / emulator: I2011 (3086027538000H5, android-arm64, Android 13 / API 33)
- Tessdata downloaded: yes (eng, hin, guj tessdata_fast)   Fonts fetched: yes (NotoSansDevanagari, NotoSansGujarati, AtkinsonHyperlegible + bundled Poppins, Inter)

## Done
- M0: Scaffolded Flutter project (`com.samyukt.listenleaf`), copied brandkit assets & fonts, fetched tessdata, added approved dependencies, verified debug APK build.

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
