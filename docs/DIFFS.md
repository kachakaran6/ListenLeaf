# DIFFS.md - audit trail of approved changes

One row per commit/task. Hash from `git rev-parse --short HEAD`. "Checks" = CHECKLIST sections run + result. Never delete rows.

| Date | Task | Commit | Files (summary) | Checks (A/B/C/D/E) | Notes / deviations |
|---|---|---|---|---|---|
| (kit) | Kit created | - | docs/, brandkit/, scripts/ | n/a | Starting point supplied by owner |
| 2026-12-16 | M0 Scaffold | f45cdb3 | pubspec.yaml, assets/, android/, ios/, lib/main.dart, test/widget_test.dart | A: pass | compileSdk=37 (D18), kotlin.incremental=false |
| 2026-12-16 | M1 Theme + shell | 99b397d | lib/core/{theme,widgets,l10n,router}, lib/app.dart, lib/main.dart, HomeScreen, placeholders, widget_test.dart | A, B: pass | Wrapped HomeScreen header for 2.0x text-scale; removed unused var in theme.dart |
| 2026-12-16 | M2 Settings | 3f4251b | features/settings/{domain,data,presentation}, packs_screen.dart, app.dart, app_router.dart, strings.dart, settings_repository_test.dart | A, B: pass | Full SettingsScreen + live preview + 3 repository unit tests |
| 2026-12-16 | M3 Text core + tests | a7f4ab5 | lib/core/utils/{result,script_detector,line_splitter}.dart, test/core/utils/text_core_test.dart | A: pass | 22 unit tests for Result, ScriptDetector, and LineSplitter |
| 2026-12-16 | M4 Pick, crop, enhance, quality | 61fc6e9 | AndroidManifest.xml, permission_service.dart, features/scan/{domain,data,presentation}, image_prep_service_test.dart | A, B: pass | Isolate auto-contrast + Laplacian blur/dark scoring; UCropActivity configured |
| 2026-12-16 | M5 OCR: ML Kit | c01874f | build.gradle.kts, ocr_engine.dart, mlkit_ocr_engine.dart, scan_flow_provider.dart, scan_review_screen.dart, test_assets/, mlkit_ocr_engine_test.dart | A, B: pass | Added text-recognition-devanagari:16.0.1 (D19) and 5 OCR unit tests |
| 2026-12-16 | M6 OCR: Tesseract + auto | b08fe75 | tesseract_ocr_engine.dart, ocr_coordinator.dart, scan_flow_provider.dart, test_assets/gujarati_sample.png, ocr_coordinator_test.dart | A, C: pass (unit) | Auto heuristic (D6), 5 tests, debug APK 308.6 MB (D20); on-device guj OCR not run |
| 2026-12-16 | M7 Library data | 1353dd5 | file_store.dart, features/library/{domain,data,presentation}, scan_review_screen.dart, page_repository_test.dart | A, B: pass | sqflite DB + 320px thumbs + search/fav/grid/undo + 5 repo tests |
| 2026-12-16 | M8 Reader UI | bdc195c | features/reader/{domain,presentation}, app_router.dart, library_screen.dart, scan_review_screen.dart, reader_screen_test.dart | A, B: pass | 15% accent + 4dp bar, focus mode, auto-scroll, chrome auto-hide, 3 widget tests |
| 2026-12-16 | M9 TTS | 5e2f7d8 | AndroidManifest.xml, haptics.dart, tts_engine.dart, flutter_tts_engine.dart, tts_controller.dart, voice_missing_dialog.dart, reader_screen.dart, tts_controller_test.dart | A, C: pass (unit) | Speed mapping + offline voice check (D21), 5 tests; device audio not verified |
| 2026-12-16 | M10 Translation + packs | 23951d7 | AndroidManifest.xml, features/translation/{domain,data,presentation}, reader_{state,provider,screen}.dart, translation_test.dart | A, B, C: pass (unit) | INTERNET + allowBackup=false, D12 pivot check, 5 tests; device pack download not verified |
| 2026-12-16 | M11 Edit, share, clear data | c6a342e | edit_text_screen.dart, reader_{provider,screen}.dart, settings_screen.dart, edit_and_clear_test.dart | A, B: pass | Edit text + re-split, rename, SharePlus, Clear all data, 3 tests |
| 2026-12-16 | M12 Polish + a11y | edde941 | state_views.dart, library_screen.dart, reader_screen.dart, strings.dart, a11y_and_polish_test.dart | A, B: pass | Scrollable state views, 48dp toggle, WCAG AA + 2.0x text-scale tests |
| 2026-12-16 | M13 Release + icons/splash | 4b4bff0 | pubspec.yaml, android/res/, ios/Runner/, proguard-rules.pro, README.md, HANDOVER.md | A, B, E: pass | Split APKs: arm64-v8a 63.0MB, armeabi-v7a 50.2MB, x86_64 66.4MB; iOS unverified |
