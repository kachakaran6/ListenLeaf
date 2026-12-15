# MENTAL-MODEL.md - ListenLeaf in plain English (so you never lose control of your own app)

## What the app is, in one breath
You photograph a book page. The phone finds the words (OCR), chops them into lines, and a voice reads them to you one line at a time. You can also see/hear the same page in English, Hindi or Gujarati. Nothing ever leaves the phone.

## The six moving parts
1. **Eyes - OCR.** ML Kit reads English and Hindi. It cannot read Gujarati, so a second engine (Tesseract) with Gujarati "knowledge files" (traineddata) does that. Both hand back lines of text.
2. **Scissors - line splitter.** Turns messy OCR output into clean, ordered lines. This is the most important code to unit-test, because everything else walks over these lines.
3. **Mouth - TTS.** The phone's own voices. We never use internet voices. If the phone lacks a voice (common for Gujarati), the app politely tells you where to install it.
4. **Translator.** ML Kit translation, on-device. It needs a one-time download of language packs (the only time the app uses internet). Hindi <-> Gujarati goes through English, so English must be present.
5. **Shelf - library.** A small database (one table: pages) plus the image files in the app's private folder.
6. **Look & feel - theme.** One place (`core/theme`) holds all colours, sizes, fonts. Change it there and the whole app changes. Five accent colours; light/dark mode; 3D buttons.

## The one rule behind everything
**Offline first.** If a feature would need the internet, the answer is "no", except the one-time translation pack download.

## How to check the app is healthy (no coding needed)
1. Put the phone in airplane mode. 2. Scan a page. 3. Hear it. 4. Switch to Hindi/Gujarati. 5. Save, close the app, reopen from Library.  If all five work, the core promise holds.

## Who to blame when something breaks
- Words wrong or missing -> OCR (photo quality, wrong language chosen, tessdata).
- No sound / wrong accent -> missing phone voice pack.
- Translation says "download" -> packs not installed.
- Looks off -> theme tokens, not individual screens.

## Files you should know
`docs/ROADMAP.md` what is next · `docs/HANDOVER.md` where we are · `docs/BUGS.md` what went wrong · `docs/CONSTRAINTS.md` the rules the AI must obey · `brandkit/` the look.

## What the AI is NOT allowed to do (your safety net)
Add servers or tracking, add random packages, touch your brand files, rewrite files it was not asked to, or say "done" without running the checklist.
