# SPEC.md - ListenLeaf product spec (source of truth, owner-supplied, verbatim)

Build a complete, production-quality Flutter app (Android + iOS, Dart null-safety, Material 3) called "ListenLeaf": students upload a photo of a book page and hear it read aloud line by line, with optional translation. The app must be 100% OFFLINE after first setup. Do NOT add any backend, server, login, analytics, or cloud API.

## Core flow
1. Home: "Scan Page" (camera) and "Upload Image" (gallery). Include crop/rotate and auto-contrast before OCR. Warn if the image is blurry or dark.
2. OCR (on-device): use google_mlkit_text_recognition (Latin + Devanagari scripts) for English/Hindi. For Gujarati, which ML Kit does not support, use flutter_tesseract_ocr with bundled guj.traineddata, eng.traineddata, and hin.traineddata in assets. Let the student pick the page language or use auto-detect. Preserve line order from OCR blocks and lines.
3. Reader screen: show the extracted text split into lines/verses. Tap any line to start from there. The current line is highlighted (focus mode), with the rest dimmed and the current line auto-scrolled to center.
4. Audio (offline): use flutter_tts with the device's offline voices (set the language per text: en-IN, hi-IN, gu-IN). Controls: play/pause, previous/next line, repeat line, auto-advance, speed (0.5x to 1.5x), pitch, and a pause between lines (0 to 5 s) for dictation mode. If an offline voice is missing, show a friendly dialog guiding the user to install the voice pack in system settings. Do not fall back to online TTS.
5. Translation (offline): use google_mlkit_translation for English <-> Hindi <-> Gujarati. Provide a language chip selector (Original / English / हिंदी / ગુજરાતી). On first use, offer a "Download language packs" screen (one-time, Wi-Fi), show download status and size, and allow deleting packs. After download, everything works with airplane mode on. Translated text is read aloud using the matching TTS voice, and the original/translated view can be toggled per line.
6. Library: save scanned pages locally (sqflite or drift + app documents directory): thumbnail, title, date, language, and extracted text. Support rename, delete, and favorites. Allow editing OCR text manually to fix mistakes. Also allow sharing the text via the system share sheet.
7. Settings: theme (Light / Dark / System), accent color picker (5 options), font size, line spacing, dyslexia-friendly font toggle, default language, voice, speed, and pause between lines, language pack manager, and "Clear all data".

## Architecture
- Clean architecture: feature-first folders (scan, reader, library, settings, translation, core).
- State management: Riverpod. Navigation: go_router. Local storage: drift or sqflite + shared_preferences.
- Handle permissions (camera/photos) gracefully, with empty, loading, and error states everywhere.
- Accessibility: min 48dp tap targets, semantic labels, WCAG AA contrast, respect system text scaling.
- Add basic unit tests (line splitting, state handling) and a README with setup steps (Tesseract data, ML Kit models, voice pack installation).

## Brand kit (implement as a ThemeExtension + design tokens file)
- Name: ListenLeaf. Tagline: "Read it. Hear it. Learn it."
- Logo: a simple open-book/leaf icon with a sound-wave arc. Generate it as a vector (CustomPainter or SVG asset) and create an adaptive app icon and splash screen.
- Typography (bundled in assets, no Google Fonts network calls): Poppins for headings, Inter for body, Noto Sans Devanagari and Noto Sans Gujarati for regional text, and Atkinson Hyperlegible or OpenDyslexic as the optional reading font. Scale: Display 32, Title 22, Body 18 (reader text 20 and adjustable), Caption 13.
- Shape and spacing: 8pt grid, 16 to 20dp corner radius on cards, soft elevation, generous whitespace, calm and distraction-free.
- Neutrals:
  - Light: background #F7F8FA, surface #FFFFFF, text #1B1F2A, muted #6B7280
  - Dark: background #0F1220, surface #171B2D, text #ECEFF7, muted #9AA3B8
- Five user-selectable accent colors, each with a tuned light and dark variant:
  1. Focus Indigo #4F46E5
  2. Leaf Green #16A34A
  3. Ocean Teal #0D9488
  4. Sunrise Amber #F59E0B
  5. Berry Rose #E11D48
  The accent drives buttons, the active-line highlight (accent at 15% opacity with a left accent bar), the progress indicator, and chips.
- Focus-first UI: a single primary action per screen, a minimal reader chrome that auto-hides during playback, a large central line highlight, a "Focus Mode" toggle that dims all other lines, and subtle motion only (150 to 250 ms ease-out, no flashy animations).
- Icons: Material Symbols Rounded. Haptic feedback on play/pause.

## Deliverables
Full project code, pubspec.yaml with all dependencies, Android and iOS permission config, asset declarations, a theme.dart with the brand tokens, and the README. Make sure the project builds and runs with `flutter run`. Prioritize offline reliability over extra features.

---
## Owner add-ons (from the owner's message, same authority as the spec)
- App id / package name: **com.samyukt.listenleaf**.
- Mobile stack: Flutter. A backend (NestJS + PostgreSQL + Docker, deployed with Coolify) is allowed ONLY if truly needed. For ListenLeaf it is NOT needed: the spec forbids any backend. Build none.
- UI: exactly 5 accent colours (provided in brandkit, hand-tuned, not AI-looking), **3D buttons**, totally premium, feel-good UI, **dark and light mode both superb**.
- Brand kit (logo, colour theme, fonts) is provided in `brandkit/`. Use it, do not redesign it.
