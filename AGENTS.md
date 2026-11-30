# AGENTS.md

## Project

FocusQuest is a Flutter study timer that turns focus sessions into quests and rewards completion with XP. Phase 1 covers the study flow and personal progress. Phase 2 adds friend connections and a shared XP leaderboard. Prefer simple Dart code that both teammates can read, review, and explain. Read the [product record](_documentation/project_documentation/product_development_record.md) and [ARCHITECTURE.md](ARCHITECTURE.md) before planning an implementation change.

## Commands

Run these from the repository root as applicable to Flutter work.

```sh
flutter pub get
flutter analyze
flutter test
```

Run `flutter pub get` during setup or after dependency changes. Run `flutter analyze` and, once tests exist, `flutter test` before opening a pull request with Flutter changes. Report actual results and any checks that could not run.

## Planned layout

| Path | Responsibility |
| --- | --- |
| `lib/models/` | Quest and session records and pure progression rules |
| `lib/data/` | Local persistence and data conversion, plus backend access in Phase 2 |
| `lib/state/` | Quests, active session, history, and progression, plus Friends state in Phase 2 |
| `lib/screens/` | Quests, New Quest, Focus Timer, and Profile & Stats, plus Friends in Phase 2 |
| `lib/widgets/` | Reusable UI such as quest cards and difficulty chips |
| `test/` | Unit and widget tests |

Check the current repository layout before naming files in a task plan.

## Conventions

- Keep transient field values and controllers with the form. Expose app-wide state through the shared `ChangeNotifier` and `Provider`.
- Keep XP calculations and session-result rules outside widget build methods.
- Pass events from reusable stateless widgets through callbacks. Update shared collections through their state owner.
- Dispose of form controllers, timer callbacks, and lifecycle observers through their owners.
- Use invented study records and test accounts in fixtures and demos. Keep quest details out of the friends leaderboard.
- Keep Phase 1 tasks scoped to the study flow and personal progress. For Phase 2, enforce friendship visibility and shared XP integrity in the backend, and test account isolation and duplicate submissions.

## Git workflow

- Start from a GitHub issue or task brief with written acceptance criteria and a list of files in scope.
- Use a task branch for implementation work. Track issues through Backlog, Sprint Backlog, In Progress, In Review, and Done.
- The author reviews the full diff before opening a pull request. The other teammate reviews it before merging into protected `main`. This describes the team workflow.
- The team handles commits, pushes, and pull requests unless the task delegates those actions.

## Boundaries

- Keep edits within the task’s file list. Flag any additional files and explain the dependency.
- Follow approved choices for dependencies, state management, and storage. Bring proposed dependencies to the team before editing `pubspec.yaml`.
- Preserve acceptance coverage. If a requirement changes, update the corresponding test and record the reason.
- Check [open questions](_documentation/internal_notes/open_questions.md) when implementation depends on an unresolved product rule.
- Use [_harness/roles/](_harness/roles/) for specialist reviews. The role guides inherit these instructions and the scope of the current task.

## Completion report

List the files changed, acceptance criteria addressed, checks actually run and their results, and behavior still awaiting verification.
