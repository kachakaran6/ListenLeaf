# ListenLeaf

**Read it. Hear it. Learn it.**

ListenLeaf (`com.samyukt.listenleaf`) is a 100% offline Flutter reading-aloud app for Android and iOS. Photograph or upload a book page, extract ordered lines on-device, and listen line by line with optional offline translation between **English**, **Hindi**, and **Gujarati**.

## Features

- **Offline OCR:**
  - English & Hindi via `google_mlkit_text_recognition` (Latin + Devanagari).
  - Gujarati (and hard-page fallback) via `flutter_tesseract_ocr` with bundled `eng.traineddata`, `hin.traineddata`, and `guj.traineddata`.
  - Auto-detection script heuristic with manual language override.
- **Image Prep:** Crop/rotate (`image_cropper`), isolate-based auto-contrast, and blur/darkness quality warnings.
- **Calm Reader:** Line-by-line focus mode (dimming surrounding lines, 15% accent highlight + 4dp left bar), auto-center scroll, auto-hiding playback chrome, and adjustable font size, line spacing, and Atkinson Hyperlegible reading font.
- **Offline Audio (TTS):** `flutter_tts` using device offline voices only (`en-IN`, `hi-IN`, `gu-IN`) with speed (0.5x–1.5x), pitch, dictation pause between lines (0–5 s), repeat, auto-advance, and a friendly dialog if an offline voice pack is missing.
- **Offline Translation:** On-device translation (`google_mlkit_translation`) with a one-time Wi-Fi Language Pack Manager (`Settings > Download language packs`). Note: Hindi ↔ Gujarati pivots through English, so English is required for that pair.
- **Local Library:** Saved pages in SQLite (`sqflite`) + thumbnails in the app documents directory, search, favorites, rename, delete with 5s undo, manual text editing, and system share sheet.
- **Themes:** Light, Dark, and System modes with 5 hand-tuned WCAG AA accent palettes and 3D `ChunkyButton` controls.

## Setup (Windows PowerShell)

1. **Fetch bundled fonts (Noto Sans Devanagari, Noto Sans Gujarati, Atkinson Hyperlegible):**
   ```powershell
   powershell -ExecutionPolicy Bypass -File brandkit\fonts\scripts\fetch_fonts.ps1
   ```
   Copy into `assets\fonts\` if refreshing from `brandkit\fonts\`.

2. **Fetch Tesseract traineddata (`eng`, `hin`, `guj` tessdata_fast):**
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\fetch_tessdata.ps1
   ```

3. **Install Flutter packages & run tests:**
   ```powershell
   flutter pub get
   flutter analyze
   flutter test
   ```

4. **Run on a connected Android device:**
   ```powershell
   flutter run
   ```

5. **Build split-per-ABI release APKs:**
   ```powershell
   flutter build apk --release --split-per-abi
   ```

## Phone Setup for 100% Offline Use

1. **Offline TTS Voices:** On Android, open **Settings > System > Languages & input > Text-to-speech output > Google Speech Services > Install voice data** and download **English (India)**, **Hindi (India)**, and **Gujarati (India)**. ListenLeaf never falls back to online TTS.
2. **Offline Translation Packs:** Open ListenLeaf **Settings > Download language packs** on Wi-Fi to download English, Hindi, and Gujarati (~30 MB each). After downloading, enable Airplane Mode—everything works offline.

## Known Limitations

- **iOS:** Configured in `ios/Runner/Info.plist`, but **UNVERIFIED** (built on Windows without macOS/Xcode). ML Kit Text Recognition on iOS only supports Latin script; Devanagari/Gujarati OCR on iOS requires Tesseract fallback.
- **Gujarati Offline TTS:** Availability depends on the device's installed TTS engine.
- **OCR Accuracy:** Heuristic quality warnings help catch dark/blurry photos, but heavily skewed or handwritten pages are out of scope for v1.
