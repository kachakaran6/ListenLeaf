# BUGS.md - ledger of hallucinations, regressions and fixes

Log EVERYTHING surprising: invented APIs, wrong package names, things that "compiled in your head" but did not, regressions, flaky tests, device-only issues.
Format: `B<n> | date | type (HALLUCINATION / REGRESSION / PLUGIN / DEVICE / UX) | symptom | root cause | fix | test that prevents recurrence | status`

| # | Date | Type | Symptom | Root cause | Fix | Prevent | Status |
|---|---|---|---|---|---|---|---|

## Pre-seeded risks (verify early; convert to rows when confirmed or ruled out)
- R1 PLUGIN: ML Kit Devanagari model on Android/iOS may need an extra dependency/config beyond the Dart package. Read google_mlkit_text_recognition README at M5.
- R2 PLUGIN: flutter_tesseract_ocr may need NDK/ABI settings or specific tessdata_config.json format; first-run copy of traineddata to documents dir. Read its README at M6. Backup plugin: tesseract_ocr.
- R3 DEVICE: flutter_tts rate scale differs Android vs iOS (D9).
- R4 DEVICE: Android Google TTS may use network voices; `isLanguageInstalled` alone may not prove an offline voice (D10). Test in airplane mode.
- R5 DEVICE: Gujarati (gu-IN) offline voice may not exist on iOS or some Android phones. Dialog must explain; never go online.
- R6 PLUGIN: ML Kit translation model download needs INTERNET and sometimes Wi-Fi/unmetered conditions; handle failure states.
- R7 BUILD: image_cropper needs UCropActivity in AndroidManifest and a theme; iOS needs no extra plist keys but check README.
- R8 BUILD: APK size growth from Tesseract + 3 models + fonts (record in DECISIONS).
- R9 UX: auto-scroll centring jitter on long lines; use a single ensureVisible per index change.
- R10 FONT: variable Noto fonts only render default weight in Flutter unless FontVariation is used.
