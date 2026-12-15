# FLOW.md - how data moves (no APIs, no auth: everything is local)

## 0. Trust boundary
```
 [ Phone ]  everything below runs here
 camera/gallery -> app -> ML Kit / Tesseract / TTS / sqflite / files
 ----------------------------------------------------------------
 [ Internet ]  touched ONLY by: ML Kit translation model download (user taps "Download")
```
No auth, no tokens, no API keys, no user accounts.

## 1. Scan -> text
```
Home (Scan Page | Upload Image)
  -> PermissionService (camera) -> image_picker -> File(original)
  -> Review screen: image_cropper (crop/rotate) -> File(cropped)
  -> ImagePrepService [isolate]: auto-contrast, blur score, dark score -> File(enhanced) + QualityReport
       if blurry/dark: warning banner with "Retake" (primary) / "Use anyway"
  -> user picks language chip (Auto | English | हिंदी | ગુજરાતી)
  -> OcrCoordinator
       en/hi  -> MlKitOcrEngine (Latin / Devanagari)
       gu     -> TesseractOcrEngine (guj+eng)
       auto   -> ML Kit first, detect script, fallback Tesseract (D6)
  -> OcrResult{blocks[lines[text, box]]}  (order: blocks top-to-bottom, lines in block order)
  -> LineSplitter -> List<TextLine>
  -> scanFlowProvider holds a DRAFT -> Reader opens as /reader/draft
  -> user taps Save (or auto-saved on first play) -> PageRepository.insert
       (image -> documents/pages/<id>.jpg, thumbnail 320px -> documents/thumbs/<id>.jpg, row in sqflite)
```
States: idle | picking | permissionDenied | cropping | preparing | qualityWarning | recognising | empty(no text found) | error | done.

## 2. Reader + audio
```
readerProvider(pageId) -> lines[], viewMode per line (original|translated), currentIndex
ttsProvider:  play(index)
   -> language for the line's DISPLAYED text (original lang or translated lang)
   -> VoiceChecker (D10): ok? else VoiceMissingDialog (stop)
   -> flutter_tts.speak(line)
   -> onComplete: if autoAdvance -> wait gap (D11) -> play(index+1) else idle
   pause / next / prev / repeat / seek(tap line)  all cancel the pending gap
UI listens to currentIndex -> highlight (accent 15% + 4dp bar), dim others (focus mode), scroll to centre (Scrollable.ensureVisible alignment 0.5, 200ms ease-out)
Chrome (app bar + controls): visible when paused; fades after ~3 s of playing; any tap brings it back.
```

## 3. Translation
```
Language chip (Original | English | हिंदी | ગુજરાતી)
  -> packsProvider: required models installed?
       no  -> PacksPrompt (one tap -> Packs screen)  [only network use]
       yes -> TranslationService.translateLines(lines, from, to)  (on-device, cached per session)
  -> reader shows translated lines; per-line toggle flips that line between original and translated
  -> TTS speaks whichever text the line currently shows, with the matching voice
Packs screen: list en/hi/gu with size, status (not downloaded | downloading | ready), Download (Wi-Fi hint) and Delete.
```

## 4. Library
```
Reader Save -> pages row.   Library list: thumbnail, title, date, language, favourite star; search by title/text.
Open -> /reader/:id.  Rename (dialog) | Delete (confirm + undo snackbar 5 s, files removed after) | Favourite toggle
Edit text -> multi-line editor, one line per row; Save updates `text`, sets edited=1, re-splits lines.
Share -> share_plus with the current text (original or translated).
```

## 5. Settings
Preferences persisted immediately via SettingsRepository; `themeProvider` rebuilds MaterialApp. "Clear all data": confirm dialog (type nothing, just a destructive button) -> delete sqflite rows, page/thumb files, preferences; keep downloaded language packs unless user also taps "Delete language packs".

## 6. Failure paths (all must exist)
camera permission denied (permanently denied -> "Open settings") · gallery cancelled · image too large (downscale to 3000px long edge) · no text found · OCR exception · Tesseract data missing · voice missing · pack missing · pack download failed/no Wi-Fi · DB error · out of storage.
