# ROLLBACK.md - safe Git recipes (PowerShell). Commit BEFORE risky work, so there is always somewhere to go back to.

## Before a risky change
```powershell
git status                      # must be clean
git add -A; git commit -m "checkpoint: before <what>"
git tag cp-<short-name>         # easy to find later
```

## Undo uncommitted edits to ONE file
```powershell
git restore path\to\file.dart
```

## Undo ALL uncommitted edits (destroys unsaved work)
```powershell
git restore .
git clean -fd -n                # dry run: shows untracked files that would be deleted
git clean -fd                   # only if the dry run list is OK
```

## Undo the last commit but keep the changes
```powershell
git reset --soft HEAD~1
```

## Undo a commit that is already part of history (safe, keeps history)
```powershell
git revert <commit-hash>
```

## Go back to a checkpoint/milestone, keep a copy of the failed attempt
```powershell
git switch -c failed-<name>         # save the broken state on a branch
git switch main
git reset --hard cp-<short-name>    # or m<n>-done
```

## Compare / recover one file from another commit
```powershell
git diff cp-<short-name> -- path\to\file.dart
git restore --source=cp-<short-name> -- path\to\file.dart
```

## pubspec / dependency mess
```powershell
git restore pubspec.yaml pubspec.lock
flutter clean; flutter pub get
```

## Native config mess (Android)
```powershell
git restore android\
flutter clean; flutter build apk --debug
```

## Rules
- Never `git push --force`. Never rewrite history on shared branches.
- After any rollback: re-run CHECKLIST section A, log the cause in BUGS.md, note it in DIFFS.md.
- Tag every finished milestone: `git tag m<n>-done`.
