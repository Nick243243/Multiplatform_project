# FocusQuest

FocusQuest is a Flutter study timer with light RPG progression. Students create quests with a subject, difficulty, and duration. Completing a focus session earns XP, while giving up records a failed session with zero XP.

- **Phase 1** delivers the study timer, personal progression, weekly study time by subject, and session history.
- **Phase 2** adds authentication, an API connection, online friend connections, and a friends XP leaderboard. The study flow remains usable offline and without an account.

## Team

- Slwanes George Aziz Ghattas (@gazizghattasslwa)
- Hu Yao Xiang Nicola (@Nick243243)

## Project status

The app includes quest creation, editing and deletion, a focus timer, personal progression and SQLite storage. Friends adds account registration, invitations and shared XP. Guest mode works independently of the API.

## Run Friends locally

Use Node.js 22.22 or newer. From the project root, start the API in its own terminal.

```sh
node backend/server.mjs
```

The service listens on `127.0.0.1:8787`. It creates `backend/focusquest.db` locally. Leave it running while using Friends. The Flutter web build below uses this endpoint. For a different server, set `--dart-define=FOCUSQUEST_API=https://your-host` on Flutter run or build and set `FOCUSQUEST_ORIGIN` to the exact permitted browser origin on the server. Physical devices need a reachable HTTPS endpoint. The bundled server binds to this computer's loopback interface.

### Try the two-account demo

1. Open the app in two tabs. In each, go to **Friends → Sign in or register → Create account** and choose a different invented username and password. Sign-in lasts until reload, sign-out or session expiry. Sign in again to reopen that account's saved quests.
2. Send an invitation using the other username. Refresh Friends in the second tab and accept. Refresh the first tab. Each board should show both names.
3. Start a 15-minute Medium quest while connected. Confirm the timer says **Eligible for shared XP**. Completing it adds 30 XP. Give Up adds zero. Refresh the other board. A third, unrelated account should only see itself.
4. To check recovery, stop the API after starting a ranked session. Finish the timer, restart the API, then refresh Friends twice. The original account receives one award. Guest sessions and sessions started offline stay personal.
5. Remove or block a friend using their ranking menu. Refresh both boards to verify that visibility ends.

Run `node --test backend/server.test.mjs` to exercise the API with an isolated database and a controlled clock. The default Flutter tests also start a temporary Node server to verify the client and SQLite retry path.

## Run and verify

From the project root, run the web app with a fixed port so the browser can find its saved data on the next launch.

```sh
flutter pub get
flutter run -d chrome --web-port 8765
```

For a repeatable browser restart check, use a regular browser profile and serve the local build on the same host and port each time. The following commands include Flutter's web resources locally.

```sh
flutter build web --no-web-resources-cdn
python3 -m http.server 8765 --bind 127.0.0.1 --directory build/web
```

Open [FocusQuest locally](http://127.0.0.1:8765/). Browser data belongs to that browser profile and origin. Clearing site data removes those records.

Run `dart format --output=none --set-exit-if-changed .`, `flutter analyze`, `flutter test` and `flutter test --platform chrome`. The Chrome storage tests use links in `test/data/` to the same worker and WebAssembly files served by the app. Regenerate those files after updating SQLite packages with `dart run sqflite_common_ffi_web:setup --force`.

## Project documents

1. [Project idea, market, regulations, and possible users](_documentation/project_documentation/product_development_record.md#1-project-investigation)
2. [Acceptance criteria](_documentation/project_documentation/acceptance_criteria.md)
3. [Use cases and user journeys](_documentation/project_documentation/product_development_record.md#3-use-cases-and-user-journeys)
4. [High-level architecture assessment](ARCHITECTURE.md#high-level-assessment)
5. [Initial roadmap](_documentation/project_documentation/initial_roadmap.md)

- [Open questions](_documentation/internal_notes/open_questions.md)
- [Decision records](_documentation/decision_records/)
- [Instructions for coding assistants](AGENTS.md)
