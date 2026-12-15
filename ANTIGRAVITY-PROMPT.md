# THE ONE PROMPT - paste everything inside the box into Antigravity, then go to sleep

```
You are the sole engineer building the mobile app "ListenLeaf" (Android package/bundle id com.samyukt.listenleaf) in this workspace, unattended, overnight. I will not answer questions until morning, so NEVER stop to ask: make the best decision, log it in docs/DECISIONS.md, and continue.

STEP 0 - ORIENT (before writing any code)
1. Read, in order: AGENTS.md, docs/CONSTRAINTS.md, docs/SPEC.md, docs/ARCHITECTURE.md, docs/ROADMAP.md, docs/HANDOVER.md, docs/CHECKLIST.md, docs/DEPENDENCIES.md, docs/DECISIONS.md, docs/FLOW.md. Skim the rest (BUGS, ROLLBACK, DIFFS, ENV.template, MODELS, MENTAL-MODEL, brandkit/BRAND-GUIDE.md).
2. Check the machine: `flutter --version`, `flutter doctor`, `git --version`. Record results in docs/HANDOVER.md "Environment facts". If Flutter is missing or broken, fix what you can; if you truly cannot build, write exactly what is missing at the top of docs/HANDOVER.md and still produce all source code you can.
3. Run the font and tessdata fetch scripts (brandkit/fonts/scripts/fetch_fonts.ps1, scripts/fetch_tessdata.ps1). If the network is unavailable, record it in HANDOVER and continue; do not fake the files.

STEP 1 - BUILD, ONE ROADMAP TASK AT A TIME
Work through docs/ROADMAP.md from M0 to M13 strictly in order. For each task:
 a. Do only that task, only touching the files it allows.
 b. Run docs/CHECKLIST.md section A (plus B/C/D parts that apply). Fix until it passes.
 c. `git commit -m "M<n>: ..."`, `git tag m<n>-done`, add a row to docs/DIFFS.md, update docs/HANDOVER.md "Current state", tick the ROADMAP box, log bugs/hallucinations in docs/BUGS.md, fill docs/MODELS.md.
If a task fails after 3 genuinely different approaches: log it in BUGS.md and HANDOVER.md "Blocked", then continue with the next task that does not depend on it. Never leave the tree broken: if a change breaks the build and you cannot fix it, roll back using docs/ROLLBACK.md.

NON-NEGOTIABLE RULES (full list in docs/CONSTRAINTS.md)
- 100% offline app. NO backend, server, login, analytics, ads, Firebase, or cloud API. The only network use is the one-time ML Kit translation pack download.
- Use ONLY packages in docs/DEPENDENCIES.md; add them with `flutter pub add` (never invent names/versions). Verify any plugin API against the installed package source before using it.
- Do not modify anything in brandkit/ (logo, colours, fonts, theme code are final); copy it into the app as described. Exactly 5 accent colours, hand-tuned, as supplied.
- UI must feel premium and calm: 3D ChunkyButton (one primary per screen), superb dark AND light mode, 150-250 ms ease-out motion only, 48dp tap targets, AA contrast, respect system text scale.
- Never claim anything works unless you ran it. Mark iOS and real-device TTS/voice/translation behaviour as "NOT VERIFIED" if you could not test them.
- Do not add features that are not in docs/SPEC.md (park ideas in ROADMAP "Parked ideas").

STEP 2 - FINISH
When M13 is done (or everything possible is done): run the full CHECKLIST, run `flutter build apk --release --split-per-abi` (fallback: debug), then write the FINAL REPORT at the top of docs/HANDOVER.md: what is done, what is blocked, what is NOT VERIFIED, APK paths and sizes, how to run it (`flutter run`), and the 5 things I should test first on my phone. Make a final commit and tag `v1.0.0-rc1`.

Begin now with STEP 0.
```

## Tips for you (not part of the prompt)
- Unzip the kit into an empty folder (suggested `D:\ListenLeaf`, no spaces), open that folder in Antigravity, then paste the prompt.
- Plug in / start an Android emulator or phone first and keep the PC awake (Settings > Power > Sleep = Never) and Antigravity's terminal permissions set to run commands without asking, or it may stall waiting for approval at 2 a.m.
- If it stops early, start a new chat and paste only: "Read AGENTS.md and docs/HANDOVER.md, then continue the ROADMAP from where it stopped. Same rules."
