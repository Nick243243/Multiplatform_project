# FocusQuest

FocusQuest is a Flutter study timer with light RPG progression. Students create quests with a subject, difficulty, and duration. Completing a focus session earns XP, while giving up records a failed session with zero XP.

- **Phase 1** delivers the study timer, personal progression, weekly study time by subject, and session history.
- **Phase 2** adds authentication, an API connection, online friend connections, and a friends XP leaderboard. The study flow remains usable offline and without an account.

## Team

- Slwanes George Aziz Ghattas (@gazizghattasslwa)
- Hu Yao Xiang Nicola (@Nick243243)

## Project status

This repository currently contains a comment-only file skeleton. The app is not implemented or ready to run until the TODOs are filled. Riverpod/go_router and SQLite are working choices, but their ADRs still need both teammates' approval. The course API and sign-in approach must be verified and selected before the online slice is implemented.

## Run and verify

With the Flutter SDK installed, fetch dependencies from the repository root:

```sh
flutter pub get
```

After implementation starts, run `dart format`, `flutter analyze`, and `flutter test`. The platform runner folders are already present; do not regenerate them as part of normal setup.

## Project documents

1. [Project idea, market, regulations, and possible users](_documentation/project_documentation/product_development_record.md#1-project-investigation)
2. [Acceptance criteria](_documentation/project_documentation/acceptance_criteria.md)
3. [Use cases and user journeys](_documentation/project_documentation/product_development_record.md#3-use-cases-and-user-journeys)
4. [High-level architecture assessment](ARCHITECTURE.md#high-level-assessment)
5. [Initial roadmap](_documentation/project_documentation/initial_roadmap.md)

- [Open questions](_documentation/internal_notes/open_questions.md)
- [Decision records](_documentation/decision_records/)
- [Instructions for coding assistants](AGENTS.md)
