# FocusQuest Open Questions

The choices below are working proposals confirmed by Nicola on 2026-12-17. They are not team decisions until both teammates agree. Keep the related ADRs proposed and do not add dependencies or implement unresolved behavior before the team confirms it.

## Working proposals

- **Shared state and navigation:** Riverpod with `go_router`, as described in ADR 002.
- **Personal storage:** SQLite, subject to target-platform compatibility and team approval in ADR 001.
- **Offline use:** Creating quests, running sessions, and viewing personal progress must not require sign-in or a network connection.
- **Online features:** Authentication and the course API are intended for Friends and the leaderboard. Check the course API contract first; its availability and suitability are not yet verified.
- **Timer lifecycle:** A session continues against its saved deadline while the app is backgrounded or terminated. On return or relaunch, resume if time remains or finalize once if the deadline has passed. No background notification is promised.
- **XP approach:** Successful-session XP depends on duration and difficulty. The exact formula and progression rules remain open.

## Phase 1

### Q-01: Session lifecycle

**Working proposal:** Backgrounding, locking, or terminating the app does not pause a session. Persist its start time and deadline; reconcile it on resume/relaunch. An explicit **Give Up** fails the session with zero XP. Confirm this behavior with both teammates, including whether a notification is needed.

### Q-02: Quest durations

The product record gives 15, 30, and 60 minutes as initial examples. Decide whether those are the complete Phase 1 choices or whether custom durations and limits are needed.

### Q-03: XP formula

XP should depend on both duration and difficulty. Agree on the exact formula, rounding, and any limits before implementing rewards.

### Q-04: Progression and study totals

Agree on XP thresholds per level, streak definition and calendar boundary, badge definitions, and how weekly study time is calculated (including failed sessions and the start of the week).

### Q-05: SQLite and supported targets

SQLite is the current working choice. Confirm target platforms and verify a compatible integration and restart/recovery behavior before accepting ADR 001 or adding a package.

## Phase 2 and course final requirement

The course grading guide requires a functional API connection and an authentication flow before final assessment. Keep the study flow usable offline and without an account; plan authentication and API use for online features.

### Q-06: Course API and backend contract

Check whether the course provides an API suitable for authentication, friend connections, and leaderboard data. If it does not, compare alternatives and record the choice before adding a backend dependency.

### Q-07: Sign-in and credential storage

Choose the sign-in flow and secure token storage. Record any package or service choice and its privacy implications before implementation.

### Q-08: Friend lifecycle

Decide how students discover, approve, remove, and block friends, and what happens to leaderboard visibility when a connection ends.

### Q-09: Leaderboard rules

Choose the ranking period, tie handling, refresh behavior, and the fields friends may see. Quest titles, subject tags, and personal session history remain private.

### Q-10: Phase 1 XP carry-over

Decide whether XP earned before sign-in can count toward the shared leaderboard and how it is associated with an account.

### Q-11: Offline synchronization and retries

Define when eligible XP is queued and submitted, how pending or rejected awards appear, and how retries avoid counting an award twice.

### Q-12: Account and data lifecycle

Define sign-out and account-switch behavior, account deletion, retention, and how local records are handled on shared devices.
