# Notes

## 2026-12-18 · Stage 2 local implementation

- AC-10 and AC-11. The guest database keeps Stage 1 data. Registration and login use the Node.js API. Each account opens its own local database. A reload returns to guest mode until the account signs in again.
- AC-12. Invitations, acceptance, decline, cancellation, removal and blocking are enforced in the backend. The ranking lists the current user and active friends. Tests cover two connected users and an unrelated third account.
- AC-13. SQLite schema 3 queues outcomes for registered timers only. A Flutter test started an isolated Node API, dropped a committed response, switched profiles, signed back in and verified a single 30 XP award. The test clock advances independently of the local preview.
- AC-14. Tests cover loading, empty ranking, connection failure, refresh, session expiry and an old response arriving after sign-out.
- Verification on this Mac: all 24 default Flutter tests, 23 Chrome tests and 3 Node tests passed. The test that starts a Node subprocess runs on the Dart VM. Analysis reported `No issues found!` and formatting checked 45 files with zero changes. The web build with local resources and unsigned iOS debug build passed. Local app and script requests returned 200, API preflight returned 204 and an unauthenticated ranking request returned 401.
- Android build stopped because the SDK is missing. Physical phone operation and hosted deployment are unverified. The demo uses a loopback server and requires two browser tabs for two identities. See the [local demo](README.md#try-the-two-account-demo) and [ADR 003](_documentation/decision_records/003_friends_api.md).

## 2026-12-18 · Stage 1 persistence and handoff

- [Issue #8](https://github.com/Nick243243/Multiplatform_project/issues/8) builds on PR #7. The Stage 1 portion of ADR 001 is accepted. The main entry point now opens local SQLite through the repository providers. Browser storage uses IndexedDB at the current origin. A previous in-memory preview has no saved database to import.
- AC-01–AC-05 and AC-08–AC-10 retain form, completion, cancellation, progress and signed-out behavior. The quest menu supports editing and confirmed deletion. Active quests stay locked during a session. History keeps the original title, subject, duration and difficulty.
- AC-06 and AC-07 checks cover reopening the database before, at and after the deadline, two restarts after Give Up, one XP award after retries, rollback after an insert fails and upgrading a version 1 database. The native tests use a temporary SQLite file. The Chrome tests use SQLite WebAssembly and IndexedDB.
- Flutter 3.50.1 on Apple Silicon. Dependency resolution succeeded, formatting checked 36 files with zero changes, analysis reported `No issues found!` and all 19 tests passed on both the default runner and Chrome. The web build with local resources and the unsigned iOS debug build passed. Local HTTP checks returned 200 for the app, SQLite worker and WebAssembly.
- The Android debug build stopped because the Android SDK is missing. No iOS simulator runtime is installed. Physical device relaunch, lock/unlock and screen-reader checks remain open. The widget suite checks a 320-pixel layout with text enlarged to 160%. See the [handoff examples](./_documentation/project_documentation/team_implementation_plan.md#handoff-examples-for-nicola) for Nicola's review of Q-03 and Q-04.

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
