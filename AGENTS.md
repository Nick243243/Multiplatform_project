# AGENTS.md

Instructions for coding agents working in this project.

## Project

FocusQuest is a Flutter study timer that turns focus sessions into quests and rewards completion with XP. Phase 1 covers the study flow and personal progress. Phase 2 adds friend connections and a shared XP leaderboard. Prefer simple Dart code that both teammates can read, review, and explain.

## Project knowledge (read before planning)

- Product record: [_documentation/project_documentation/product_development_record.md](_documentation/project_documentation/product_development_record.md)
- Architecture: [ARCHITECTURE.md](ARCHITECTURE.md)
- Decisions: `_documentation/decision_records/` (never contradict an accepted one)
- Acceptance criteria: [_documentation/project_documentation/acceptance_criteria.md](_documentation/project_documentation/acceptance_criteria.md)
- Open questions: [_documentation/internal_notes/open_questions.md](_documentation/internal_notes/open_questions.md)
- Notes and work log: [NOTES.md](NOTES.md) (read the latest entries)

## Roles

Specialist reviews use [_harness/roles/](_harness/roles/). The implementer edits only the files named in the task. A reviewer reads the diff and comments, and never edits.

## Commands

Run from the repository root.

```sh
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

`flutter analyze` must report `No issues found!` and every test must pass. Report the actual output and any check that could not run.

## Allowed packages

ADR 003 approves `http` for the Friends API. The Node.js service uses built-in modules. Run `node --test backend/server.test.mjs` for backend changes.

`flutter_riverpod` (state), `go_router` (navigation), `material_ui` (Material components) and the Flutter SDK's `flutter_test` (tests). ADR 001 approves `sqflite` on mobile, `sqflite_common_ffi_web` on web and `sqflite_common_ffi` for native tests. Anything else, such as a backend SDK, needs a decision record and team agreement before `pubspec.yaml` is edited.

## Layout

| Path | Responsibility |
| --- | --- |
| `lib/main.dart` | `ProviderScope` and the app widget |
| `lib/router.dart` | All routes and the not-found view |
| `lib/models/` | Quest and session records, pure progression rules. No Flutter imports |
| `lib/data/` | One repository per kind of data. Methods return Futures |
| `lib/state/` | Riverpod providers for shared state |
| `lib/screens/` | Quests, New Quest, Focus Timer, Profile & Stats (Friends in Phase 2) |
| `lib/widgets/` | Reusable UI such as quest cards and difficulty chips |
| `test/` | Unit and widget tests |

Check the current repository layout before naming files in a task plan.

## Code standards

- Shared data lives in Riverpod providers declared by hand with `Notifier` (`AsyncNotifier` once data is loaded asynchronously). Do not use code generation.
- Use `ref.watch` in `build` and `ref.read` in callbacks. Replace state, never mutate it in place. Never change a list you were given.
- Form input and controllers stay local to their screen and are disposed there.
- Route with go_router. Paths carry stable IDs. A screen never imports another screen.
- No requests, writes, timers or XP calculations inside `build`.
- Logic that depends on time takes the time as a parameter. Do not call `DateTime.now()` inside logic.
- Use invented study records and test accounts in fixtures and demos. Keep quest details out of the friends leaderboard.
- Keep Phase 1 tasks scoped to the study flow. For Phase 2, enforce visibility and XP integrity on the backend, not only in the app.

## Commit standards

Conventional Commits (`feat:`, `fix:`, `test:`, `docs:`, `refactor:`), then a body with Story, Task and Done, then trailers `Refs:`, `Standards:`, `AI-Agent:` and `Reviewed-by:`.

## Git workflow

- Start from a GitHub issue with written acceptance criteria and a list of files in scope.
- Use a task branch. Track issues through Backlog, Sprint Backlog, In Progress, In Review, and Done.
- The author reviews the full diff before opening a pull request. The other teammate reviews it before merging into protected `main`.
- Update `AGENTS.md`, `ARCHITECTURE.md`, decision records and `NOTES.md` in the same pull request as the code.
- The team handles commits, pushes, and pull requests unless the task delegates those actions.

## Boundaries

- Keep edits within the task's file list. Flag any additional files and explain the dependency.
- Do not delete or weaken tests to make them pass. If a requirement changes, update the test and record the reason.
- Check the open questions before implementing an unresolved product rule.
- Never add secrets or real personal data.

## Completion report

List the files changed, acceptance criteria addressed, checks actually run and their results, behavior not verified, and the documentation that needs updating.
