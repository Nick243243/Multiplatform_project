# FocusQuest

FocusQuest is a Flutter study timer with light RPG progression. Students create quests with a subject, difficulty, and duration. Completing a focus session earns XP, while giving up records a failed session with zero XP.

- **Phase 1** delivers the study timer, personal progression, weekly study time by subject, and session history.
- **Phase 2** adds online friend connections and a friends XP leaderboard.

## Team

- Slwanes George Aziz Ghattas (@gazizghattasslwa)
- Hu Yao Xiang Nicola (@Nick243243)

## Project status

The current Flutter scaffold opens to a blank screen. The Phase 2 backend and sign-in approach are still to be decided.

## Run and verify

With the Flutter SDK installed, run these commands from the repository root to generate missing platform runners, fetch dependencies, and launch the starter app on a supported device or emulator.

```sh
flutter create --empty --no-pub --project-name multiplatform_project .
flutter pub get
flutter run
```

After changing Flutter code, run `flutter analyze`. Run `flutter test` once the project has tests.

## Project documents

1. [Project idea, market, regulations, and possible users](_documentation/project_documentation/product_development_record.md#1-project-investigation)
2. [Use cases and user journeys](_documentation/project_documentation/product_development_record.md#3-use-cases-and-user-journeys)
3. [High-level architecture assessment](ARCHITECTURE.md#high-level-assessment)
4. [Initial roadmap](_documentation/project_documentation/initial_roadmap.md)

- [Open questions](_documentation/internal_notes/open_questions.md)
- [Instructions for coding assistants](AGENTS.md)
