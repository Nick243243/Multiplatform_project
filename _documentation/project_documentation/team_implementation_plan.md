# FocusQuest delivery plan

George builds the offline study app first. Nicola then adds accounts, Friends and the shared XP leaderboard. A student should be able to complete a quest, give up on another and see both results after a restart before online integration begins.

## Team split

| Stage | Owner | Deliverable | Acceptance criteria | Effort |
|---|---|---|---|---:|
| 1 | George Aziz Ghattas | Quests, timer, personal XP, Profile & Stats, local storage and restart recovery | AC-01–AC-10 | 50 points |
| 2 | Hu Yao Xiang Nicola | Authenticated API, Friends, private rankings, XP synchronization and final integration | AC-11–AC-14 and regression check of AC-10 | 50 points |

These are estimates of implementation, testing, documentation and integration effort. A single online criterion can require client, server and multi-account tests. The largest uncertainties are storage across platforms and what the course API supports. After checking both, re-estimate the remaining work together. If one side grows, move a discrete task such as leaderboard UI or cross-platform testing and record the revised totals.

Both teammates contribute real discovery feedback to the course proposal, agree on product rules and review each other's changes. Each owner documents their own demo and test results. While George builds Stage 1, Nicola can verify the course API and prepare the online decisions. Online implementation starts after the offline demo.

## Starting point and decisions

**Stage 1 update · 2026-12-18** — [Issue #8](https://github.com/Nick243243/Multiplatform_project/issues/8) adds persistent storage and quest management on top of [PR #7](https://github.com/Nick243243/Multiplatform_project/pull/7). ADR 002 and the personal storage portion of ADR 001 are accepted. Device verification is tracked in [NOTES.md](../../NOTES.md). The following table records the original decision sequence.

At commit `a2c66eb` the Android, iOS and web runners exist. The Dart entry point, screens, repositories and nine test files contain TODOs. The first task is to get a running app. Keep the existing runners.

| When | Decision to record | Owner |
|---|---|---|
| Before navigation and shared state | Confirm ADR 002. The scaffold already declares Riverpod and go_router. The planning documents still require both teammates' agreement. | Both |
| Before the quest form | Set the allowed durations under Q-02. The examples are 15, 30 and 60 minutes. Confirm how students can change or remove a saved quest. | George drafts, both agree |
| Before timer and rewards | Decide Q-01 background, lock, termination and notification behavior. For Q-03, write expected XP for each duration and difficulty, including rounding and limits. | George drafts, both agree |
| Before profile calculations | Set Q-04 level thresholds, streak boundaries, badges, week start and treatment of failed study time. Write one example crossing a week boundary. | George drafts, both agree |
| Before storage work | Decide supported targets under Q-05. Verify SQLite persistence and migration on each, including web if selected. Accept ADR 001 before adding the storage package in its own pull request. | George verifies, both agree |
| Before online integration | Verify authentication, friend access and one-time awards with the course API first. Resolve Q-06–Q-12, including account switching, XP earned before sign-in, retries and data retention. Record any alternative service or package for approval. | Nicola investigates, both agree |

## Stage 1 · George's implementation sequence

Use the steps below as task briefs. For each implementation issue, copy the file scope and pass conditions into GitHub, link the relevant criteria and use a task branch. Paths in braces list individual files. Files marked **new** extend the scaffold for specific tests or storage. Include the relevant decision records and project notes in the issue scope when recording decisions.

### 1. Agree on examples and prepare verification · 4 points

Write the offline decisions above as a table of inputs and expected results. Include a successful quest, a cancellation before the deadline, a return exactly at the deadline and a week boundary. Check the target devices early. Use invented study records.

**Files** — `_documentation/internal_notes/open_questions.md`, `_documentation/decision_records/001_persistence_and_xp_sync.md`, `_documentation/decision_records/002_riverpod_and_go_router.md`, `NOTES.md`. Scope `pubspec.yaml` for the SDK's `flutter_test` development dependency with team approval. It currently arrives transitively.

**Pass** — Each decision has an agreed example or a named owner and a dependent step that waits for it. Run dependency resolution and record the initial test results.

### 2. Launch the app and navigate · 6 points

After ADR 002 approval, start a `ProviderScope` and `MaterialApp.router`. Build the three-tab shell for `/quests`, `/timer` and `/profile`. Push `/quests/new` from Quests. Use temporary empty states while the screens are built.

**Files** — `lib/{main,router}.dart`, `lib/widgets/main_navigation_shell.dart`, `lib/screens/{quests_screen,new_quest_screen,focus_timer_screen,profile_stats_screen}.dart`, **new** `test/screens/navigation_test.dart`.

**Pass** — Launch on Quests, visit all tabs, open New Quest and go back without saving. An unknown path offers a way back to Quests. Check tab labels with enlarged text at a narrow width (AC-09).

### 3. Create and select a quest in memory · 9 points

Define an immutable quest with stable ID, title, subject, difficulty and duration. Introduce an asynchronous in-memory repository. The quest provider replaces lists after successful writes. Keep form inputs and controller disposal in the screen. On save failure, retain the form and offer retry. On success, return to the list. Selecting a card stores its ID and opens the timer.

**Files** — `lib/models/{difficulty,quest}.dart`, `lib/data/quest_repository.dart`, `lib/state/{quest_provider,selected_quest_provider}.dart`, `lib/screens/{quests_screen,new_quest_screen}.dart`, `lib/widgets/{quest_card,difficulty_chip}.dart`. Tests in `test/models/quest_test.dart`, `test/data/quest_repository_test.dart`, `test/state/quest_provider_test.dart` and `test/screens/new_quest_screen_test.dart`.

**Pass** — Reject empty, whitespace-only and 81-character titles with clear messages. Accept 80 characters. Round-trip all fields, check loading, empty and error states, and verify the timer receives the selected quest (AC-01–AC-03, AC-09).

### 4. Run a session and save one outcome · 11 points

Snapshot the selected quest, session ID, start and deadline. Keep one active session in shared state across tabs. Calculate remaining time from the supplied time and deadline. Dispose of callbacks and observers. Route timeout and **Give Up** through one transition from running to finalizing. Preserve the chosen outcome and ID until the repository confirms the save. Derive XP using the agreed pure Dart rules.

**Files** — `lib/models/{study_session,progression}.dart`, `lib/data/session_repository.dart`, `lib/state/focus_session_provider.dart`, `lib/screens/focus_timer_screen.dart`. Tests in `test/models/{study_session,progression}_test.dart`, `test/data/session_repository_test.dart`, `test/state/focus_session_provider_test.dart` and `test/screens/focus_timer_screen_test.dart`.

**Pass** — Use controlled timestamps. Before the deadline, Give Up produces one Failed result with zero XP. At the deadline, completion produces one Completed result with the expected award. Race taps with expiry, switch tabs and simulate a lost save response. Retry must return the same result once. Verify the newest result appears first in state (AC-04, AC-05, AC-07).

### 5. Show personal progress · 7 points

Derive total XP and statistics from saved session results. Display level, next-level progress, streak, badges, weekly totals by subject and history with the newest entry first. Preserve the original quest snapshot if the quest changes.

**Files** — `lib/models/progression.dart`, `lib/state/progression_provider.dart`, `lib/screens/profile_stats_screen.dart`, `lib/widgets/{progression_summary,session_history_card}.dart`, `test/models/progression_test.dart`, **new** `test/screens/profile_stats_screen_test.dart`.

**Pass** — Check an empty profile, both session outcomes, XP just below and exactly at a level boundary, consecutive and missed days, badge thresholds and two subjects across a week boundary. Compare the screen with the examples from step 1 (AC-04, AC-05, AC-08).

### 6. Restore data and reconcile the timer · 9 points

After Q-05 and ADR 001 approval, add the approved storage integration in a dedicated pull request. Keep the repository interfaces. Implement versioned storage, a tested migration and unique session IDs. Persist the active session before starting the countdown. Save the outcome and clear the active record in one transaction. On launch or resume, apply the agreed Q-01 rule before showing the timer.

**Files** — `pubspec.yaml`, `lib/main.dart`, **new** `lib/data/local_database.dart`, `lib/data/{quest_repository,session_repository}.dart`, `lib/state/{quest_provider,focus_session_provider}.dart`, `test/data/{quest_repository,session_repository}_test.dart`, `test/state/focus_session_provider_test.dart`, **new** `test/data/local_database_test.dart`.

**Pass** — Reopen offline before, at and after the deadline. Under the proposed rule, resume only while time remains and finalize an expired session once. Reopen again and compare history and XP. Test migration, a failed write and a committed write whose response was lost (AC-06, AC-07, AC-10).

### 7. Demonstrate and hand over · 4 points

**Files** — `test/screens/{navigation,new_quest_screen,focus_timer_screen,profile_stats_screen}_test.dart`, `NOTES.md`, `ARCHITECTURE.md` and `AGENTS.md` for the agreed implementation and verification record.

**Pass** — With the network off and signed out, create two quests, complete one and give up on the other. Relaunch twice. Show both quests, the failed entry first, exactly one XP award and the expected weekly totals. Repeat on each agreed target. Check backgrounding, lock, termination, narrow layout, enlarged text and accessible control names. Record devices and results (AC-01–AC-10).

Give Nicola an invented completed and failed example with stable session IDs, outcomes, timings, difficulty, duration and expected personal XP. Agree which fields the server needs for validation. Keep titles, subjects and personal history private. Nicola owns the decision on eligibility with the team and the backend calculation of shared XP.

#### Handoff examples for Nicola

These are invented local results for 2026-12-14, in local time. Each row represents a different session.

| Session ID | Start | Deadline | End | Difficulty | Minutes scheduled | Outcome | Personal XP |
|---|---|---|---|---|---:|---|---:|
| `demo-001` | 09:00 | 09:15 | 09:15 | Medium | 15 | Completed | 30 |
| `demo-002` | 09:16 | 09:31 | 09:16:10 | Medium | 15 | Failed | 0 |

From an empty profile the expected result is 30 XP, level 1, 70 XP to level 2, one day of streak, the first badge and 15 minutes credited to the first subject. The failed entry appears first. Reopening twice preserves those totals. Retry the first ID to check duplicate handling. Q-10 and Q-11 still govern whether and when these local outcomes can count toward shared XP.

For the manual demo, open two 15-minute Medium quests. Start the first, reload during the countdown and return to the timer. Close the app and reopen after its original deadline. Start the second quest and tap Give Up. Check Profile against the examples, then edit or delete a quest and reopen twice. History should still show the original details. Use the same browser profile, host and port throughout. The automated test in [local_database_test.dart](../../test/data/local_database_test.dart) advances a controlled clock.

## Stage 2 · Nicola's delivery checklist

The local implementation uses the [ADR 003](../decision_records/003_friends_api.md) rules. See the [two-account demo](../../README.md#try-the-two-account-demo) and [verification results](../../NOTES.md). The physical-device demo remains pending.

| Points | Work | Evidence |
|---:|---|---|
| 5 | Verify course API capabilities and agree on the backend, data ownership and online rules | Document supported operations, access limits and any gaps before choosing packages. |
| 10 | Implement sign-in, credential storage, sign-out and authenticated API calls | Two test accounts return the correct identities. Switching accounts keeps data isolated (AC-11). |
| 10 | Implement friend discovery, approval, removal and backend visibility checks | Connect A and B once. Exclude C and verify access ends after removal (AC-12). |
| 10 | Synchronize eligible awards and validate XP on the server | Retry a lost response using the same account and session ID. Count a completion once, a failure zero times and prevent cross-account retries (AC-13). |
| 9 | Build Friends and ranked XP screens, including navigation, ordering and retries | A and B see refreshed rankings with display identity and XP only. Exercise loading, empty, offline and retry states (AC-12, AC-14). |
| 6 | Integrate, test and document the final course demo | Demonstrate a real authenticated request, interrupt connectivity during a quest, verify offline use and show the updated ranking from the other account (AC-10–AC-14). |

## Verification for both stages

Run `flutter pub get` during setup and after dependency changes. Before review, run `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test` and `flutter test --platform chrome`. Record results and any device checks still pending.

Use the [product record](product_development_record.md), [acceptance criteria](acceptance_criteria.md), [roadmap](initial_roadmap.md), [architecture](../../ARCHITECTURE.md), [open questions](../internal_notes/open_questions.md), [storage decision](../decision_records/001_persistence_and_xp_sync.md) and [state and routing decision](../decision_records/002_riverpod_and_go_router.md) when writing issues.
