# ListenLeaf AI Kit - START HERE

App: **ListenLeaf** - `com.samyukt.listenleaf` - "Read it. Hear it. Learn it."
Flutter, Android + iOS, 100% offline, NO backend (so NestJS/Postgres/Docker/Coolify are intentionally unused).

## Do this
1. Unzip into an empty folder, e.g. `D:\ListenLeaf`.
2. Open that folder in Antigravity.
3. Open `ANTIGRAVITY-PROMPT.md`, copy the prompt in the box, paste it, send. Sleep.

## What is inside
```
START-HERE.md             this file
ANTIGRAVITY-PROMPT.md     the ONE prompt
AGENTS.md / CLAUDE.md / CODEX.md     global AI instructions (#5)
docs/
  SPEC.md                 your full feature spec, verbatim (source of truth)
  CONSTRAINTS.md  (#1)    ARCHITECTURE.md (#2)   DECISIONS.md (#3)   FLOW.md (#4)
  HANDOVER.md (#6)        CHECKLIST.md (#7)      BUGS.md (#8)        ROADMAP.md (#9)
  ROLLBACK.md (#10)       DEPENDENCIES.md (#11)  DIFFS.md (#12)      ENV.template.md (#13)
  MODELS.md (#14)         MENTAL-MODEL.md (#15)
brandkit/
  BRAND-GUIDE.md          logo rules, feel, usage
  logo/                   SVG + PNG: app icon, colour/white/mono mark, light/dark lockups
  icons/                  iOS 1024, Android adaptive fg/bg/monochrome, Play 512 + ICON-SETUP.md
  splash/                 light + dark splash logos
  colors/                 COLORS.md + listenleaf_tokens.json (5 accents, light+dark, AA-checked)
  fonts/                  Poppins + Inter (bundled), FONTS.md, fetch scripts for the rest
  flutter/                theme.dart, design_tokens.dart, chunky_button.dart (3D), listenleaf_logo.dart
scripts/                  fetch_tessdata.ps1/.sh (Gujarati/Hindi/English OCR data)
```

## Honest notes (read once)
- **Fonts:** Poppins and Inter are bundled. Noto Sans Devanagari, Noto Sans Gujarati and Atkinson Hyperlegible could not be bundled (the kit was built offline); the agent downloads them with `brandkit/fonts/scripts/fetch_fonts.ps1` (step 0 of the prompt).
- **Tesseract data** (guj/hin/eng) is also downloaded by script, not bundled.
- **Theme/Dart code was written but not compiled** (no Flutter SDK where the kit was made). The agent verifies it at milestone M1.
- **iOS** cannot be built on Windows: the agent will configure it but mark it unverified.
- **Gujarati voice** (gu-IN) may be missing on some phones, especially iPhones; the app shows the install-voice dialog and never uses online TTS, as your spec says.
- Colours: your five accent hexes are kept for the logo; light-mode Green/Teal UI fills are one shade deeper so white labels pass WCAG AA (details in `brandkit/colors/COLORS.md`).
