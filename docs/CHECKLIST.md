# CHECKLIST.md - hard verification. Prove it, do not assume it.

Run the relevant sections at the end of EVERY task. Record pass/fail in DIFFS.md. A task with any failing item is NOT done.

## A. Always (every task)
- [ ] `flutter pub get` OK, no new unapproved dependency (diff pubspec.yaml vs DEPENDENCIES.md)
- [ ] `flutter analyze` -> 0 issues
- [ ] `flutter test` -> all green (no deleted/skipped tests)
- [ ] `flutter build apk --debug` succeeds
- [ ] `git diff --stat` touches only the files named in the ROADMAP task's "Touch" list (+ docs)
- [ ] No `Colors.*`, hex literals, magic font sizes in `lib/features/**` (`grep -rnE "Color\(0x|Colors\." lib/features`)
- [ ] No banned package or network call: `grep -rnE "http|dio|firebase|sentry|posthog|admob|google_fonts" lib pubspec.yaml` shows nothing unexpected

## B. UI / brand (any UI task)
- [ ] Looks right in Light AND Dark; checked with at least Indigo and Amber (the two label-colour extremes), and a quick pass of the other 3 accents
- [ ] Exactly one primary ChunkyButton on the screen; 3D press works; disabled state visible
- [ ] Loading, empty and error states each reachable and designed
- [ ] Tap targets >= 48dp; icon-only buttons have `semanticLabel`/tooltip
- [ ] System text scale 1.0, 1.5, 2.0: no overflow/clipping (use `MediaQuery` override in a widget test or the emulator font setting)
- [ ] Animations 150-250 ms ease-out, nothing bouncing/pulsing
- [ ] Fonts: headings Poppins, body Inter, Hindi/Gujarati text renders with Noto (no tofu boxes)

## C. Offline proof (final + M5, M6, M9, M10)
- [ ] Phone in airplane mode (after packs downloaded): scan -> OCR (en, hi, gu) -> read aloud -> translate -> save -> reopen from library all work
- [ ] No runtime network call except pack download (search logs/code)
- [ ] Voice missing path: remove/disable a voice -> friendly dialog, no speech, no crash, no online fallback
- [ ] Pack missing path: translation chip prompts for download, original text still works

## D. Feature checks (map to SPEC.md)
- [ ] Home has Scan Page + Upload Image; crop/rotate + auto-contrast; blurry/dark warning appears for a dark and a blurred test image
- [ ] OCR: English page, Hindi page, Gujarati page each produce lines in correct reading order; language can be picked and Auto works
- [ ] Reader: tap line starts there; highlight (15% accent + left bar); others dimmed; auto-centre; Focus Mode toggle; chrome auto-hides while playing
- [ ] Audio: play/pause, prev/next, repeat, auto-advance, speed 0.5-1.5, pitch, gap 0-5 s (dictation) all behave; haptic on play/pause
- [ ] Translation chips Original/English/हिंदी/ગુજરાતી; per-line toggle; speech uses the matching voice
- [ ] Packs screen: size, status, download, delete
- [ ] Library: thumbnail, title, date, language; rename; delete(+undo); favourite; edit text; share sheet
- [ ] Settings: theme L/D/System; 5 accents; font size; line spacing; dyslexia font; default language; voice; speed; gap; packs; clear all data

## E. Release (M13)
- [ ] applicationId `com.samyukt.listenleaf`; app label ListenLeaf; adaptive + monochrome icon; splash light+dark
- [ ] `android:allowBackup="false"`; permissions limited to CAMERA, INTERNET
- [ ] `flutter build apk --release --split-per-abi` OK; sizes recorded in HANDOVER
- [ ] README complete; HANDOVER "Known limitations" honest (iOS unverified etc.)

## F. Anti-hallucination spot checks
- [ ] Every plugin method you call exists in the installed version (open the package source, do not trust memory)
- [ ] Every asset path in pubspec exists; every font family name matches `fonts:` declaration exactly
