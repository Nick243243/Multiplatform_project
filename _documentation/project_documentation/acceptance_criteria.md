# FocusQuest Acceptance Criteria

These are intended observable outcomes for the project. Criteria that depend on an open product decision must not be implemented until the corresponding question is agreed and recorded in [open questions](../internal_notes/open_questions.md).

## Phase 1: offline study flow

1. **AC-01 — Required title:** Saving a quest with a blank or whitespace-only title shows a helpful validation message and does not save the quest.
2. **AC-02 — Title length:** A title longer than 80 characters cannot be saved and the form explains the limit. A title of exactly 80 characters can be saved.
3. **AC-03 — Quest details:** A saved quest has a title, subject, Easy/Medium/Hard difficulty, and a duration from the team-approved choices in Q-02. It appears in the quest list.
4. **AC-04 — Completed session:** When a session reaches its deadline, exactly one `Completed` result is saved and displayed first in history. XP is awarded according to the agreed Q-03 formula.
5. **AC-05 — Give Up:** Tapping **Give Up** before the deadline saves exactly one `Failed` result, awards zero XP, and displays it first in history.
6. **AC-06 — Restart recovery:** After closing and reopening the app, saved quests, session history, and progression are restored from local storage without requiring a network connection or sign-in.
7. **AC-07 — Timer recovery:** Using the agreed Q-01 lifecycle behavior, reopening before the deadline restores the remaining time; reopening at or after the deadline finalizes the session at most once.
8. **AC-08 — Personal progress:** Profile & Stats displays total XP, level and progress to the next level, streak, badges, weekly study time by subject, and newest-first session history. The calculation details follow Q-03 and Q-04.
9. **AC-09 — Small screens and accessibility:** The core screens do not overflow at a narrow phone width. Text can be enlarged, and controls have meaningful accessible labels.

## Online features and course final gate

10. **AC-10 — Offline core:** A student can create a quest, start and finish or give up a session, and review personal progress while signed out and offline.
11. **AC-11 — API and authentication:** Before final assessment, the app has a working authentication flow and makes a functional request to the selected backend API, as required by the [course grading guide](https://mdaniolagh.github.io/multiplatform/resources/PROJECT_GRADING/).
12. **AC-12 — Friends-only visibility:** A signed-in student can use the agreed friend flow and see the leaderboard for current friends. An unconnected account cannot see the ranking. Friend entries contain display identity and XP, not quest titles, subject tags, or personal session history.
13. **AC-13 — Safe XP retry:** A qualifying award is counted once for an account and session ID. Retrying after a lost response does not duplicate it; a failed session contributes zero XP.
14. **AC-14 — Online errors:** Loading, empty, and connection-error states are distinguishable, with a clear retry action where retry is safe.

The team must also complete the course proposal and discovery evidence using real sources and feedback. Do not present hypotheses or generated user personas as research findings. See the [product development record](product_development_record.md) and the [course proposal template](https://mdaniolagh.github.io/multiplatform/templates/project-proposal/PROPOSAL_TEMPLATE/).
