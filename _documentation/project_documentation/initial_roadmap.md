# FocusQuest initial roadmap

The project starts from the minimal Flutter scaffold. Milestones are ordered by dependency and finish with an observable result. Assign GitHub issues, owners, and dates when the team plans the work.

## Phase 1 study timer and personal progression

| Stage | Deliverable | Exit check |
| --- | --- | --- |
| 1 · Project setup and quests | Add platform runners for the agreed targets, build the three-tab shell, and implement the New Quest form and quest list. | Demo a valid quest and rejection of empty and overlong titles. Pass the quest form validation tests and check the layout at a narrow width. |
| 2 · Timer and outcomes | Start a selected quest, show its countdown, and record completion and **Give Up** outcomes with the agreed XP. | Demo both outcomes. Pass the completion and cancellation tests, including one result per session. Check the agreed focus lifecycle on target devices. |
| 3 · Persistence and profile | Restore quests and results, display levels and weekly totals, and implement agreed streak and badge rules. | Relaunch after creating a quest and recording one completed and one failed session. Verify quests, history order, total XP, and study totals by subject. |

## Phase 2 friends and XP competition

Begin Phase 2 after the team can demonstrate the complete Phase 1 study flow and restore its results after relaunch.

| Stage | Deliverable | Exit check |
| --- | --- | --- |
| 1 · Accounts and backend | Choose the backend and sign-in approach. Define shared account fields and data ownership. | Sign in independently with two test accounts and verify that each session resolves to the correct identity. |
| 2 · Friend connections | Implement the agreed friend discovery and connection flow and display current friends. | Connect the two test accounts and verify that each sees the other once. Check that a third account has no connection to either. |
| 3 · XP leaderboard | Synchronize eligible XP and rank connected friends by the agreed period. Handle failed loads and retried submissions. | Complete a qualifying quest and verify the updated board from the other account. Retry a submission and verify it counts once. Check that the third account and private study details are absent from the board. |

## Decisions needed during delivery

- Before implementing duration validation, confirm available duration choices and limits.
- Before implementing rewards or lifecycle handling, confirm XP and focus rules.
- Before wiring Phase 1 storage, confirm target platforms and review the device storage proposal in [ADR 001](../decision_records/001_persistence_and_xp_sync.md).
- Before implementing Phase 2 Friends, settle the backend, sign-in, friend discovery, ranking, connection-loss behavior, and whether Phase 1 XP counts on the board.
- Before finalizing Profile & Stats, confirm streak, badge, and weekly total rules.

## Review and demonstration

Link pull requests to their issue and acceptance criteria. Include verification results and have the other teammate review each diff. For the Phase 1 demo, complete one quest, give up on another, and relaunch to show both outcomes in **Profile & Stats**. For the Phase 2 demo, connect two test accounts, complete a quest on one, and show the updated XP and ranking from the other.

See [open questions](../internal_notes/open_questions.md) and the [architecture test plan](../../ARCHITECTURE.md#quality-and-tests).
