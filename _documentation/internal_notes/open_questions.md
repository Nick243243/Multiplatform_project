# FocusQuest Open Questions

## Stage 1 decisions · 2026-12-18

George approved Nicola's Riverpod and go_router proposal (ADR 002), SDK widget tests and the Q-01 deadline behavior, including relaunch and no notifications. Q-02 uses 15, 30 and 60 minutes. Q-05 targets Android, iOS and web. George accepted the Stage 1 storage decision in ADR 001.

George selected the following working rules for Nicola's review on this branch. For Q-03, Easy, Medium and Hard earn 1, 2 and 3 XP respectively per scheduled minute on completion. A failed session earns zero. For Q-04, level 1 begins at zero with 100 XP per level. Count completions only for weekly minutes, streaks and badges. Use local completion dates, Monday weeks, consecutive days and badges at 1, 5 and 10 completions.

## Working proposals

- **Shared state and navigation:** Riverpod with `go_router`, as described in ADR 002.
- **Personal storage:** SQLite under ADR 001.
- **Offline use:** Creating quests, running sessions, and viewing personal progress must not require sign-in or a network connection.
- **Online features:** The course reference API covers authentication and moods. ADR 003 selects a local Node.js API for Friends and ranked sessions.
- **Timer lifecycle:** A session continues against its saved deadline while the app is backgrounded or terminated. On return or relaunch, resume if time remains or finalize once if the deadline has passed. No background notification is promised.
- **XP approach:** Successful-session XP depends on duration and difficulty. The exact formula and progression rules remain open.

## Phase 1

### Q-01: Session lifecycle

**Agreed.** Continue against the original deadline during backgrounding, locking and termination. Reconcile on resume or relaunch without notifications. Give Up before the deadline fails the session with zero XP. Relaunch support depends on Q-05.

### Q-02: Quest durations

The Stage 1 choices are 15, 30 and 60 minutes.

### Q-03: XP formula

Nicola to review the working rates above. A completed 30-minute quest awards 30, 60 or 90 XP respectively.

### Q-04: Progression and study totals

Nicola to review the progression rules above. The current streak includes yesterday while today is still open. Completing a quest after midnight credits its minutes to the local completion date.

### Q-05: SQLite and supported targets

**Accepted.** Use sqflite on Android and iOS, sqflite_common_ffi_web on web and sqflite_common_ffi for native tests. Record device results separately in [NOTES.md](../../NOTES.md).

## Phase 2 and course final requirement

George approved the Stage 2 rules in [ADR 003](../decision_records/003_friends_api.md) on 2026-12-18. The questions below record the original scope. Account deletion and retention remain pre-launch decisions.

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
