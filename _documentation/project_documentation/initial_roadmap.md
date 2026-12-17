# FocusQuest initial roadmap

The project starts from a comment-only Flutter scaffold. Milestones are ordered by dependency and finish with an observable result. Assign GitHub issues, owners, and dates when the team plans the work.

## Stage 0 · Discovery and team decisions

Complete the course proposal and discovery evidence using real conversations, sources, and feedback. Confirm Riverpod/go_router, SQLite and the timer lifecycle with both teammates; verify the course API contract and agree on the remaining product rules before the related implementation issues are opened. Keep ADRs proposed until both teammates agree.

**Exit check:** the proposal links to its evidence; the open questions have owners and decisions or explicit deferrals; each implementation issue lists measurable acceptance criteria and files in scope.

## Phase 1 study timer and personal progression

| Stage | Deliverable | Exit check |
| --- | --- | --- |
| 1 · Project setup and quests | Add platform runners for the agreed targets, build the three-tab shell, and implement the New Quest form and quest list. | Demo a valid quest and rejection of empty and overlong titles. Pass the quest form validation tests and check the layout at a narrow width. |
| 2 · Timer and outcomes | Start a selected quest, show its countdown, and record completion and **Give Up** outcomes with the agreed XP. | Demo both outcomes. Pass the completion and cancellation tests, including one result per session. Check the agreed focus lifecycle on target devices. |
| 3 · Persistence and profile | Restore quests and results, display levels and weekly totals, and implement agreed streak and badge rules. | Relaunch after creating a quest and recording one completed and one failed session. Verify quests, history order, total XP, and study totals by subject. |

## Phase 2 online features and XP competition

The course requires a functional API connection and an authentication flow by final assessment. These features may remain separate from the offline, no-login study flow, but Phase 2 is not optional for the final course submission.

Begin Phase 2 after the team can demonstrate the complete Phase 1 study flow and restore its results after relaunch.

| Stage | Deliverable | Exit check |
| --- | --- | --- |
| 1 · Accounts and backend | Verify the course API first; choose the sign-in approach and secure credential storage. Define shared account fields and data ownership. | Demonstrate a functional API request and sign in independently with two test accounts; verify each session resolves to the correct identity. |
| 2 · Friend connections | Implement the agreed friend discovery and connection flow and display current friends. | Connect the two test accounts and verify that each sees the other once. Check that a third account has no connection to either. |
| 3 · XP leaderboard | Synchronize eligible XP and rank connected friends by the agreed period. Handle failed loads and retried submissions. | Complete a qualifying quest and verify the updated board from the other account. Retry a submission and verify it counts once. Check that the third account and private study details are absent from the board. |

## Decisions needed during delivery

- Confirm the duration choices, XP formula, progression rules, and timer lifecycle in [open questions](../internal_notes/open_questions.md).
- Confirm target platforms and accept [ADR 001](../decision_records/001_persistence_and_xp_sync.md) before adding SQLite or its package.
- Accept [ADR 002](../decision_records/002_riverpod_and_go_router.md) with both teammates before implementing shared state and navigation.
- Verify the course API contract and decide authentication and secure token storage before adding online dependencies.
- Settle friend discovery, ranking, connection-loss behavior, and whether Phase 1 XP counts on the board.
- Complete the course proposal and discovery records without presenting assumptions as user evidence.

## Review and demonstration

Link pull requests to their issue and acceptance criteria. Include verification results and have the other teammate review each diff. For the Phase 1 demo, complete one quest, give up on another, and relaunch to show both outcomes in **Profile & Stats**. For the Phase 2 demo, connect two test accounts, complete a quest on one, and show the updated XP and ranking from the other.

See [open questions](../internal_notes/open_questions.md) and the [architecture test plan](../../ARCHITECTURE.md#quality-and-tests).
