# CONSTRAINTS.md - the blacklist. Read before EVERY task. Violations = revert.

## C1. Network and privacy (hard, from the spec)
- NO backend, server, API, login, accounts, analytics, crash reporting, ads, or telemetry. No Firebase, Sentry, PostHog, AdMob, Crashlytics.
- NO runtime network calls from app code. The ONLY allowed network activity is the ML Kit translation model download (one-time, user-initiated, from the "Download language packs" screen). Nothing else.
- Android `INTERNET` permission: allowed in the manifest ONLY because ML Kit model download needs it. Do not use it for anything else. Never add `ACCESS_NETWORK_STATE`-driven logic beyond a "you are offline / on Wi-Fi" hint.
- NO online TTS fallback. If an offline voice is missing, show the install-voice dialog and stop.
- NO Google Fonts package or any runtime font download. All fonts are bundled assets.
- NO cloud OCR, NO cloud translation, NO cloud storage/backup. Disable Android auto-backup of app data (`android:allowBackup="false"`).

## C2. Files and folders the AI must NOT modify
- `brandkit/**` and `assets/brand/**` copies: logo, icons, splash, colour tokens, fonts. Read-only. If something looks wrong, log it in BUGS.md and ask the owner; do not redraw the logo or change hex values.
- `docs/SPEC.md`, `docs/CONSTRAINTS.md`, `docs/MENTAL-MODEL.md`: owner-controlled.
- Generated/platform files unless a task requires it: `android/gradle/wrapper/**`, `ios/Runner.xcodeproj/**` (edit only the specific keys listed in ARCHITECTURE.md section "Platform config").
- `*.traineddata` files: never edit or re-encode. Replace only through `scripts/fetch_tessdata.*`.
- No keystores, no `.jks`, no `key.properties` committed.

## C3. Dependencies
- Only packages listed as APPROVED in DEPENDENCIES.md. Adding any other package needs a DECISIONS.md entry AND a note in HANDOVER "Needs owner approval". Prefer writing 20 lines of Dart over adding a package.
- Never invent a package name or version from memory. Add with `flutter pub add <name>` so pub resolves the real version, then copy the resolved version into DEPENDENCIES.md. If `flutter pub add` says the package does not exist: it is hallucinated. Stop and log in BUGS.md.
- No code generation (build_runner, freezed, riverpod_generator, drift) in v1. Plain Dart classes and plain Riverpod providers.

## C4. Code rules
- Dart null-safety, `flutter analyze` must be clean (zero errors, zero warnings). No `// ignore` without a reason comment.
- Feature-first clean architecture (see ARCHITECTURE.md). UI never touches sqflite, ML Kit, TTS or Tesseract directly: it goes through a provider -> use case/repository -> data source.
- No hard-coded colours, font sizes or radii in feature code: only `Theme`, `ListenLeafTheme` and `LL` tokens from `core/theme`. No `Colors.*` except `Colors.transparent`.
- No hard-coded user-visible strings scattered around: put them in `core/l10n/strings.dart` (one file, simple constants; full ARB localisation is out of scope for v1).
- Do not refactor files that are not part of the current ROADMAP task. No "while I'm here" rewrites. No full-file rewrites of >150 lines without a ROLLBACK.md checkpoint (commit first).
- Never delete or weaken a test to make it pass.
- Never write `TODO: implement` stubs and report the task done. Done = CHECKLIST.md passes.

## C5. UX rules from the spec
- Min tap target 48x48 dp; semantic labels on every icon-only button; WCAG AA; respect system text scaling (never clamp textScaler below the system value).
- One primary action per screen. Motion 150-250 ms ease-out only. No bounce, shake, confetti, pulsing, parallax.
- Every async screen needs loading, empty and error states.
- Haptic only on play/pause.

## C6. Scope
- Out of scope v1: PDF import, cloud sync, accounts, flashcards, AI chat, handwriting recognition, languages other than English/Hindi/Gujarati, tablets-specific layouts, web/desktop targets.
- If a feature seems "obviously helpful" but is not in SPEC.md: do not build it. Write it to ROADMAP.md under "Parked ideas".

## C7. Environment
- Owner uses Windows. Provide PowerShell commands, not bash-only ones. iOS cannot be built on Windows: write the iOS config correctly but mark it UNVERIFIED in HANDOVER.md; never claim iOS works.
