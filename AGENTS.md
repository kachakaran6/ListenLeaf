# AGENTS.md - ListenLeaf global instructions (read first, every session)

You are building **ListenLeaf** (`com.samyukt.listenleaf`): an offline Flutter app that reads a photographed book page aloud line by line, with offline translation (English / Hindi / Gujarati). The owner is NOT available while you work (overnight run). Never wait for an answer: decide, log the decision, continue.

## Session start ritual (every new chat/session, no exceptions)
1. Read `docs/HANDOVER.md` (where we are), then `docs/CONSTRAINTS.md` (what is forbidden), then `docs/ROADMAP.md` (next task).
2. Skim `docs/ARCHITECTURE.md` and `docs/DECISIONS.md` only for the area you are touching.
3. Run `git status` and `git log --oneline -5`. Working tree must be clean before you start a task.

## Session end ritual
1. Run the CHECKLIST for the task. 2. Commit. 3. Append a row to `docs/DIFFS.md`. 4. Update `docs/HANDOVER.md` and tick the ROADMAP item. 5. Log any bug/hallucination in `docs/BUGS.md`.

## Working rules
- ONE ROADMAP task at a time, in order. Do not start the next until CHECKLIST passes and it is committed.
- Source of truth order: `docs/CONSTRAINTS.md` > `docs/SPEC.md` > `docs/ARCHITECTURE.md` > everything else.
- Prefer small diffs. Commit per task: `git commit -m "M<n>: <what>"`. Tag finished milestones `m<n>-done`.
- Before a risky change (>150 lines rewritten, dependency bump, native config) commit a checkpoint (see `docs/ROLLBACK.md`).
- If something fails twice with the same approach, change approach; after 3 failed approaches, write it in BUGS.md and HANDOVER.md "Blocked", then move to the next task that does not depend on it.
- Never claim something works without running it. Say "not verified" when you could not run it (e.g. iOS on Windows, real-device TTS).
- Do not invent APIs. When unsure about a plugin's API, read its README/source in the pub cache (`flutter pub get` then open the package folder) before writing code.

## Tech conventions
- Flutter stable (>= 3.27), Dart 3, null-safety, Material 3. `flutter analyze` clean, `flutter test` green, `flutter build apk --debug` succeeds before any milestone is "done".
- Feature-first clean architecture (ARCHITECTURE.md). Riverpod without codegen. go_router. sqflite. No backend.
- Theme only through `core/theme` (copy of `brandkit/flutter/*.dart`). Never hard-code colours/sizes.
- Strings in `core/l10n/strings.dart`. Dart files < 300 lines; split widgets.
- Windows + PowerShell for any commands you show the owner.

## UI feel (owner priorities)
Premium, calm, feel-good. 5 hand-tuned accents (never add or alter), 3D chunky buttons (`ChunkyButton`, one primary per screen), dark and light mode both superb and tested on every screen, subtle 150-250 ms ease-out motion only. Brand assets live in `brandkit/` - use as is.

## Commit identity & git
`git init` if needed; default branch `main`; no remote push unless a remote already exists. Never commit keystores, `local.properties`, or build outputs.

## Where things are
`docs/` plans & logs · `brandkit/` logo, icons, splash, colours, fonts, Flutter theme code · `scripts/` fetch tessdata · `ANTIGRAVITY-PROMPT.md` the kickoff prompt.
