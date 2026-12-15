# ListenLeaf Brand Guide

**Name:** ListenLeaf  **Tagline:** Read it. Hear it. Learn it.
**Package / bundle id:** `com.samyukt.listenleaf`

## Logo
An open book whose right page is a leaf, with three sound-wave arcs rising from the spine: *read* (book), *learn/grow* (leaf), *hear* (waves).
Made by hand from geometric primitives (no AI image generator), so it is fully editable as vector.

| File | Use |
|---|---|
| `logo/listenleaf_app_icon.svg` | master app icon (indigo tile, white mark) |
| `logo/listenleaf_mark_color.svg` | in-app brand mark on light surfaces (indigo + green) |
| `logo/listenleaf_mark_white.svg` | on accent / dark photos |
| `logo/listenleaf_mark_mono.svg` | single colour (`currentColor`) |
| `logo/listenleaf_lockup_light/dark.svg|png` | mark + wordmark + tagline (README, store, splash) |
| `flutter/listenleaf_logo.dart` | the same mark as a `CustomPainter` (no asset load) |

Rules: clear space = height of one sound arc on all sides. Minimum size 24 px. Never recolour the leaf to a non-accent hue, never add outlines/glows, never stretch.
Lockup SVGs reference Poppins/Inter by font name; use the PNGs where fonts may be missing.

## Icons (generated)
- `icons/app_icon_rounded_1024.png` preview + Play listing source
- `icons/ios_app_icon_1024.png` full-bleed, no alpha (App Store requirement)
- `icons/android_adaptive_foreground_1024.png`, `android_adaptive_background_1024.png`, `android_monochrome_1024.png` (themed icons, Android 13+)
- `icons/play_store_icon_512.png`
- Mark sits inside the 66% adaptive safe zone.

## Splash
`splash/splash_logo_light_1152.png` (coloured mark, on #F7F8FA) and `splash_logo_dark_1152.png` (on #0F1220).
Android 12+ splash is icon-only: use the foreground PNG on the neutral background colour.

## Colour
See `colors/COLORS.md` and `colors/listenleaf_tokens.json`. Neutrals fixed by spec; five user-selectable accents each with a tuned light and dark variant, all text pairings verified to WCAG AA.
No gradients except the app-icon tile and the subtle top-lit face of 3D buttons. No purple-to-pink "AI" gradients, no neon, no glassmorphism.

## Typography
Poppins (headings) / Inter (body) / Noto Sans Devanagari + Gujarati (regional) / Atkinson Hyperlegible (optional dyslexia-friendly reading font).
Scale: Display 32 · Title 22 · Body 18 · Reader 20 (user adjustable) · Caption 13. See `fonts/FONTS.md`.

## Feel (the "premium + feel-good" rules)
1. **3D chunky buttons** (`flutter/chunky_button.dart`): solid darker edge 6 dp, top-lit face, press travels down onto the edge. One primary 3D button per screen.
2. **Soft layered surfaces**: cards 20 dp radius, no borders in light mode, very soft long shadow; in dark mode raise the surface colour instead of using shadows.
3. **Calm motion only**: 150-250 ms ease-out; nothing bounces, spins or pulses.
4. **Generous whitespace**, 8 pt grid, reader text never edge-to-edge.
5. **Active line** = accent at 15% opacity + 4 dp left accent bar.
6. **Dark mode is a first-class design**, not an inversion: deep navy #0F1220 / #171B2D, accents shift to their lighter dark variants with dark labels.
7. **Haptics**: light impact on play/pause only.
