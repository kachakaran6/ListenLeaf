# DIFFS.md - audit trail of approved changes

One row per commit/task. Hash from `git rev-parse --short HEAD`. "Checks" = CHECKLIST sections run + result. Never delete rows.

| Date | Task | Commit | Files (summary) | Checks (A/B/C/D/E) | Notes / deviations |
|---|---|---|---|---|---|
| (kit) | Kit created | - | docs/, brandkit/, scripts/ | n/a | Starting point supplied by owner |
| 2026-12-16 | M0 Scaffold | f45cdb3 | pubspec.yaml, assets/, android/, ios/, lib/main.dart, test/widget_test.dart | A: pass | compileSdk=37 (D18), kotlin.incremental=false |
