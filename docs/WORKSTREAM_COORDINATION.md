# Znayka Workstream Coordination

This file is the single source of truth for parallel development. Do not merge or continue overlapping PRs independently.

## Rules
1. `main` is protected from this work. All changes stay in feature branches until explicitly approved.
2. One active PR per shared code area. Any PR marked PAUSED is reference material only: do not merge it or build new work on top of it.
3. Before editing a shared file, check this table and the current base/head of the canonical PR.
4. Keep design/game implementation separate from curriculum generation. Gemini owns educational content; ChatGPT/code work owns UI, visuals and game mechanics.
5. Preschool work remains paused until the approved main interface is reviewed.
6. Do not run scheduled autonomous code changes while a human-directed CI/debug cycle is in progress.
7. A PR is not complete until CI tests, static analysis and Android build pass. An uploaded APK must be downloaded/verified before reporting its size.

## Canonical workstreams

| Workstream | Canonical PR | Status | Ownership / scope |
|---|---:|---|---|
| Product specification + approved home design | #16 -> #18 -> #19 | ACTIVE, sequential | Home screen, shared home widget tests, design implementation. #18 is based on #16; #19 is based on #18. |
| Gemini curriculum pipeline | #17 -> #20 | ACTIVE, sequential | Gemini contract and educational-content generation only. Keep independent from home-screen implementation. |
| Preschool experiences | None yet | PAUSED | Do not develop or merge #3, #4, #6 or #7 until the main interface is verified. Preserve their code as reference. |
| Autonomous cadence | None yet | PAUSED | #5 is not an active execution lane. No recurring autonomous edits until explicitly re-enabled. |
| Older home/test alternatives | #16 is canonical | PAUSED | #14 and #15 overlap with the canonical home-screen files. Preserve as reference; do not merge independently. |

## Required PR base relationships
- #16 targets `feature/flutter-foundation`.
- #17 targets #16's branch (`feature/autonomous-unified-hero-tests`).
- #18 targets #16's branch (`feature/autonomous-unified-hero-tests`), not the Gemini contract branch.
- #19 targets #18's branch (`feature/home-layout-game-polish`).
- #20 targets #17's branch (`feature/gemini-clear-missions`).

This makes the home/design lane and Gemini/content lane siblings after the shared product baseline, rather than making UI work depend on Gemini.

## Known overlap / do-not-merge list
- #3, #4, #6 and #7 all touch preschool screen/tests and/or shared project-status docs. They are parked until preschool work is authorized after UI review.
- #14 and #15 touch home widget tests; #15 also touches the home screen. They are parked in favor of #16 -> #18 -> #19.
- #5 introduces an autonomous schedule and is parked.
- #17 and #20 are the only active Gemini/content chain.
- #18 and #19 are the only active home/design chain after #16.

## Completion gates
1. Fix the canonical home lane and pass Flutter tests, analysis and Android debug build.
2. Verify the APK artifact exists and inspect the APK itself.
3. Review the actual interface on Android before opening preschool work.
4. Validate Gemini pipeline tests and run a small real generation batch; inspect the generated JSON before connecting it to app screens.
5. Only then start the paused workstreams, one at a time.

Update this document whenever a PR is retargeted, parked, resumed, or replaced.
