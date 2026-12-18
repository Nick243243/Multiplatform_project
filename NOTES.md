# Notes

## 2026-12-18 · Stage 1 preview

- Implemented the three-tab app, quest form and selection, focus timer, completed and failed history, XP, levels, badges, streaks and weekly subject totals. The [team plan](_documentation/project_documentation/team_implementation_plan.md) describes the work split and file scope.
- Covered AC-01–AC-05, AC-08 and the signed-out study flow in AC-10. AC-09 widget checks include a 320-pixel width and 1.6× text. Check actual devices and screen readers before handoff.
- ADR 002 accepted. George approved Flutter SDK tests and the direct Material UI dependency. Nicola's review of Q-03 and Q-04 remains open. A streak stays active through the day after the last completion.
- In-memory repositories support tab changes and resume. AC-06 and cold-start recovery in AC-07 depend on ADR 001. Verify mobile and web SQLite compatibility in the separate persistence task.
- Flutter 3.50.1 on Apple Silicon. Dependency resolution passed, formatting checked 32 files with zero changes, analysis found no issues, all 14 tests passed and the web build succeeded. The local server returned HTTP 200. Browser automation was unavailable. Android SDK and iOS Simulator runtime setup remain pending.

## 2026-12-15: project setup
- Done: platform runners generated; the app starts in Chrome with a blank screen.
- Done: `AGENTS.md` and `ARCHITECTURE.md` updated for Riverpod and go_router (ADR 002).
- Not done: packages not yet added; no screens yet.
- Traps: Android license check shows a warning in `flutter doctor`. Visual Studio is not installed, so no Windows desktop target. Fix Android before Sprint 3.
- Pending as of this entry: update the product record, which still says ChangeNotifier and Provider. Completed in the 2026-12-17 planning alignment below.

## 2026-12-17: planning alignment
- Done: aligned the product record, architecture, roadmap, acceptance criteria, and specialist role guidance with the working Riverpod/go_router and SQLite choices.
- Done: recorded the proposed timer behavior, offline-first core, and course API/authentication gate.
- Pending team approval: ADR 001 and ADR 002 remain proposed until both teammates agree. No SQLite or backend package was added.
- Pending product decisions: exact duration choices, XP formula and level curve, streak/badge/week rules, course API contract, sign-in/token storage, and Friends/leaderboard/synchronization rules.
- Pending discovery: complete the course proposal and evidence from real sources and feedback; no user research results have been invented.
- Checks: documentation-only changes; Flutter commands were not rerun.
