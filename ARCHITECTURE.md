# FocusQuest architecture

## Context

FocusQuest is a Flutter study timer. Phase 1 manages study sessions and personal progress on the device. Phase 2 adds a connected Friends area and a backend for user identities, friend connections, and the shared XP leaderboard. The current scaffold opens to a blank screen.

## High-level assessment

**Phase 1 recommendation.** Use one Flutter app with shared state and device storage. Quests, the timer, and personal statistics all depend on the same study records. A local design keeps those features usable without a network and makes restart recovery testable on each supported target. The trade-off is that progress belongs to the device unless a separate migration or sync feature is added.

**Online-slice recommendation.** Keep the countdown and personal history in the Flutter app. Add an authenticated backend for the data friends must share. The backend owns friend relationships and leaderboard awards so each device reads the same rankings. The study flow remains usable offline and without sign-in. Although this work is described as Phase 2, the course requires a functional API connection and authentication flow by final assessment.

| Architecture option | Fit and trade-off |
| --- | --- |
| Device-only study flow | Fits Phase 1 and supports restart recovery without a backend. Friends and shared rankings require a shared service. |
| Flutter app with a managed backend | A Phase 2 candidate if the service supports the target platforms, authentication, friend-only reads, and trusted one-time XP writes. Reduces infrastructure work but ties these operations to the selected service. |
| Flutter app with a custom API and database | A Phase 2 candidate if the team needs more control over ranking or award rules. Adds API deployment, database operations, and maintenance. |

The working choices are Riverpod/go_router and SQLite, pending agreement by both teammates in ADR 002 and ADR 001 respectively. Confirm SQLite compatibility on the agreed targets before adding its dependency. The course API is the first backend candidate, but its contract and availability must be verified before selection. See [ADR 001](_documentation/decision_records/001_persistence_and_xp_sync.md).

| Decision or risk | Assessment | Verification |
| --- | --- | --- |
| API and authentication | A working API connection and authentication flow are required by the course final gate. The course API is the first candidate; its contract and suitability are unverified. Login is for online features, not a prerequisite for the offline study flow. | Verify the course API contract, then sign in with two test accounts and check the agreed online flow. |
| Riverpod providers (see [ADR 002](_documentation/decision_records/002_riverpod_and_go_router.md)) | Shared state lives in `Notifier` providers in `lib/state/`, behind repositories in `lib/data/`. One owner gives every tab a consistent view of the active session, history and XP. Confine countdown-driven rebuilds to widgets that display time. | Switch tabs during a session after the lifecycle rules are defined. Check state continuity and that tick updates stay local to the timer UI. |
| Timer lifecycle | Working proposal: the session continues against a persisted deadline while the app is backgrounded or terminated. On return, resume if time remains or finalize once if the deadline passed. No background notification is promised. | After both teammates confirm Q-01, test tab changes, backgrounding, lock, process termination, and relaunch on each target. |
| One saved outcome per session | Completion and cancellation can race. Finalize through one state transition and store the XP award on the corresponding result. | Test competing completion and cancellation events, then retry a failed write with the same session ID. |
| Phase 1 persistence | Isolate device storage behind the data layer and use a stable ID for each session. | Relaunch to check personal records. See [ADR 001](_documentation/decision_records/001_persistence_and_xp_sync.md). |
| Phase 2 synchronization and visibility | Use authenticated requests to synchronize eligible XP once per session. Return display identity and XP for the signed-in user and their current friends. | Retry a submission after a lost response. Check that an unconnected account is excluded and that responses omit private study records. |

## Structure

```text
Flutter screens and reusable widgets   (go_router: lib/router.dart)
                 |
   Riverpod providers in lib/state/
           /             \
Models and rules      Repositories in lib/data/
                     /           \
      Phase 1 device storage   Phase 2 backend for
                               identity, friends, and XP
```

- `lib/main.dart` starts the app inside a `ProviderScope` and uses the router.
- `lib/router.dart` declares all routes with go_router, including the not-found view.
- `lib/screens/` contains the main screens and the New Quest form.
- `lib/widgets/` contains reusable UI that receives data and emits callbacks.
- `lib/state/` holds Riverpod providers that own quests, the active session, history, and progression. Phase 2 adds Friends state.
- `lib/models/` defines quests and session results and holds pure XP and level functions. Phase 2 adds friend connections and leaderboard entries.
- `lib/data/` holds one repository per kind of data (quests, session results). Methods return Futures. It loads and saves study records. Phase 2 adds backend operations for identity, friend connections, and shared XP.

## Screens and navigation

| Screen | Responsibilities |
| --- | --- |
| Quests | Show saved quests, open New Quest, and select a quest for the timer. |
| New Quest | Collect title, subject tag, difficulty, and duration. Validate before saving and return to Quests on success. |
| Focus Timer | Show the selected quest, the remaining time, and **Start** and **Give Up** actions. |
| Profile & Stats | Show level, total XP, progress toward the next level, streak, badges, weekly study time by subject, and newest-first history. |
| Friends (Phase 2) | Add friends, see existing connections, and compare XP on the friends leaderboard. Show loading, empty, and connection-error states. |

Quests, Focus Timer, and Profile & Stats are bottom-navigation destinations, built with a go_router shell route. New Quest opens from Quests. The entry point for Friends is a navigation design decision. The [product record](_documentation/project_documentation/product_development_record.md#3-use-cases-and-user-journeys) traces the tasks students perform across these screens.

## Layers

Dependencies point down only.

| Layer | Folder | Contains | May depend on |
|---|---|---|---|
| Screens | `lib/screens/` | Screens and their local UI state (form fields, controllers) | state, widgets, models |
| State | `lib/state/` | Riverpod providers for shared and asynchronous state | models, data |
| Widgets | `lib/widgets/` | Reusable UI | models |
| Models | `lib/models/` | Pure Dart data and logic, no Flutter imports | nothing from Flutter |
| Data | `lib/data/` | Repositories, local storage, Phase 2 API client | models |

## Routes

Defined in `lib/router.dart` with go_router. Paths carry stable IDs and never whole objects. Screens do not import other screens.

| Path | Screen |
|---|---|
| `/quests` | Quests (tab) |
| `/quests/new` | New Quest |
| `/timer` | Focus Timer (tab); the selected quest comes from state |
| `/profile` | Profile & Stats (tab) |
| any other path | Not-found view with a way back to `/quests` |

Phase 2 adds Friends and sign-in routes.

## Not yet built

Everything below is planned and does not exist yet. For Sprint 2 the repositories keep data in memory.

- SQLite device storage with a schema version and a tested migration (working choice; target support and ADR 001 approval remain pending)
- Backend API and authentication required by course final assessment; the course API remains unverified
- Friends and leaderboard, including their access, synchronization, and retry rules
- Exact timer lifecycle confirmation (Q-01), XP formula (Q-03), and progression rules (Q-04)

## Data and state

| Record | Planned fields |
| --- | --- |
| Quest | ID, title, subject tag, difficulty, duration in minutes |
| Active session | Session ID, quest details at start, start time, intended end time |
| Session result | Session ID, quest details at start, start and end times, status, XP awarded |
| Account profile (Phase 2) | Stable account ID and display identity |
| Friend connection (Phase 2) | Two account IDs with one active connection per pair |
| Leaderboard entry (Phase 2) | Display identity and XP for the chosen ranking period |

Snapshot the quest details at session start so the history stays meaningful if a quest changes later. The form owns its fields and controllers. Shared state owns the active session across screens. The working Q-01 proposal is to preserve the deadline and reconcile the session on resume or relaunch; both teammates must confirm it.

## Timer and persistence

1. Starting a quest captures its settings and computes a deadline. Timer callbacks refresh the remaining time from the deadline.
2. Countdown completion and **Give Up** use the same finalization path. The state owner checks the active session ID and marks it as finalizing before starting the asynchronous write. Later callbacks and repeated taps have no effect on that outcome.
3. Completion creates a `Completed` result with the agreed XP. **Give Up** creates a `Failed` result with zero XP.
4. The data layer saves one result per session ID. Once saved, refresh history and progression. Derive total XP from saved awards so a result and its award cannot get out of sync through separate writes.
5. Surface a save failure and retain the pending result and its session ID during retry. Retrying must yield the same stored result once, including when the first write succeeded but the caller received an error.
6. On launch, restore quests and session results. Show newest-first history and derive progression with the agreed rules.

The timer and lifecycle observers are disposed by their owners. Use the deadline rather than a tick count as the time source. The [open questions](_documentation/internal_notes/open_questions.md) track the proposed lifecycle and remaining product rules.

## Phase 2 friends and XP synchronization

1. The signed-in student completes the agreed add-friend flow. The backend records the relationship once and applies it when serving friends lists and rankings.
2. The client submits the session ID and the minimum data needed for the agreed XP checks. The backend identifies the account from the authenticated request and owns the XP shown to friends. Derive the leaderboard award from the agreed rules instead of accepting an arbitrary total from a device.
3. Record each qualifying award once per account and session ID. A retry with the same ID returns the existing outcome. A failed session adds zero leaderboard XP.
4. The Friends view refreshes from the backend and shows the signed-in user and their friends in descending XP order. The ranking period, tie handling, connectivity behavior, and whether Phase 1 XP counts are open decisions.

## Quality and tests

| Area | Verification |
| --- | --- |
| Quest form | Widget tests for empty titles, 80 and 81 characters, and valid quests appearing in the list. |
| Timer outcomes | Widget or state tests using controlled time for completion, cancellation, XP, newest-first history, and duplicate-result prevention. |
| Progression | Unit tests for XP and level boundaries and for streaks and badges after their rules are agreed. |
| Persistence | Test encoding or storage round trips and retry behavior. Relaunch after creating a quest and recording both outcomes. Check quests, history, and XP. |
| Layout and accessibility | Check a narrow mobile screen, larger text, descriptive control labels, and a resized desktop window if a desktop target is supported. |
| Friends and leaderboard (Phase 2) | Use two connected accounts and a third unconnected account to check friend visibility, ordering, privacy, XP refresh, and duplicate submission handling. |
| Connectivity (Phase 2) | Interrupt backend requests and verify clear error states and safe retry. Test the agreed session behavior when the connection drops mid-countdown. |
| Lifecycle | Verify tab switches, backgrounding, screen lock, and termination against the Q-01 behavior confirmed by both teammates. |

Run `flutter analyze` and `flutter test` for Flutter implementation work when the tests are available. Record the device, emulator, or window size used for manual checks.

## Feature planning template

```text
Feature and GitHub issue
Student goal and use case
Acceptance criteria and test cases
Affected files by layer
State owner and state transitions
Navigation and back behavior
Device data, backend impact, and failure handling
Dependencies
Accessibility and narrow-screen checks
Open decisions and scope
```
