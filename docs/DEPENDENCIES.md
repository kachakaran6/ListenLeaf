# DEPENDENCIES.md - the approved list. Nothing else may be installed.

How to add: `flutter pub add <name>` (let pub resolve the version), then fill the "Resolved" column. If the package does not exist on pub.dev it was hallucinated: stop, log in BUGS.md.
Never pin from memory. Run `flutter pub outdated` at the end and record anything blocked.

## Runtime (APPROVED)
| Package | Purpose | Notes | Resolved |
|---|---|---|---|
| flutter_riverpod | state | plain providers/notifiers, no generator | ^3.5.0 |
| go_router | navigation | | ^18.2.1 |
| sqflite | local DB | | ^2.4.7 |
| path_provider | app documents dir | | ^2.1.6 |
| path | join paths | | ^1.9.1 |
| shared_preferences | settings | | ^2.5.6 |
| image_picker | camera + gallery | D17 | ^1.2.4 |
| image_cropper | crop + rotate UI | native UCrop/TOCropViewController; needs Android activity + iOS config per README | ^12.2.1 |
| image | auto-contrast, blur/dark metrics, thumbnails | run in isolate | ^4.13.1 |
| google_mlkit_text_recognition | OCR Latin + Devanagari | verify per README how Devanagari model is included on Android/iOS | ^1.0.3 |
| flutter_tesseract_ocr | OCR Gujarati (and fallback) | needs assets/tessdata/*.traineddata + assets/tessdata_config.json. Discontinued on pub.dev, replaced by tesseract_ocr. Backup: tesseract_ocr | ^0.4.32 |
| google_mlkit_translation | offline translation | one-time model download | ^1.0.3 |
| flutter_tts | offline speech | D9, D10 | ^4.2.5 |
| permission_handler | camera/permission status + open settings | if image_picker alone suffices, skip and log | ^13.1.1 |
| share_plus | system share sheet | | ^13.3.1 |
| material_symbols_icons | Material Symbols Rounded | D16 | ^4.2960.0 |
| url_launcher | NOT approved unless needed to open TTS settings; prefer `android_intent_plus` | decide + log | (not added) |
| android_intent_plus | open Android TTS settings | Android only; guard with Platform check | ^6.1.0 |

## Dev (APPROVED)
| Package | Purpose | Resolved |
|---|---|---|
| flutter_test (sdk) | unit/widget tests | sdk |
| flutter_lints | lint rules | ^6.0.0 |
| flutter_launcher_icons | app icons from brandkit | ^0.14.4 |
| flutter_native_splash | splash from brandkit | ^2.4.8 |
| sqflite_common_ffi | run DB tests on desktop VM | ^2.4.8 |

## BANNED (never add)
firebase_* · sentry_* · posthog_* · google_mobile_ads · google_fonts · dio/http for app features · supabase · any `*_ai`/LLM/cloud OCR/TTS/translate package · freezed/build_runner/riverpod_generator/drift (v1) · any package last published >2 years ago unless there is no alternative (log it).

## Fonts and assets (not pub packages)
Poppins, Inter, NotoSansDevanagari, NotoSansGujarati, AtkinsonHyperlegible from `brandkit/fonts`; tessdata from `scripts/fetch_tessdata.*`.
