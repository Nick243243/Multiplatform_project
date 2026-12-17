# Product Development Record — FocusQuest

**Authors** — Slwanes George Aziz Ghattas (@gazizghattasslwa) and Hu Yao Xiang Nicola (@Nick243243)

## 1. Project investigation

Students can find it hard to stay focused on a study task when their phones interrupt them. FocusQuest is a study timer with light RPG progression. In Phase 1, a student starts a timed quest and earns XP by finishing under the agreed focus rules. Choosing **Give Up** records a failed session with zero XP. Phase 2 adds authentication, a backend API, friend connections, and an online XP leaderboard. The study flow remains usable offline and without an account. The course requires a working API connection and authentication flow by final assessment, so the online slice must be delivered before the project is submitted.

### Market assessment

| Product | What it offers | Implication for FocusQuest |
| --- | --- | --- |
| Forest | Virtual trees, focus tags, visual history, group sessions, and a global leaderboard. [Developer listing](https://play.google.com/store/apps/details?id=cc.forestapp) | Gamified focus and social competition are established features. Test whether students value RPG levels and a board limited to friends they know. |
| Focus To-Do | Pomodoro timing, task management, historical reports, and cross-device sync. [Official site](https://focustodo.cn/) | Task timing and reports are established features. Test whether quest setup and subject totals make a study session easy to start and review. |
| Built-in timer | Set a duration and get an alert when it ends. | This is the simplest alternative. The quest form needs to earn its extra steps by making it easier to review study time and progress. |

FocusQuest’s proposed position is a subject-based study timer where the difficulty and duration of a completed quest feed personal XP and levels. Phase 2 extends that same reward into competition among friends. Competitor feature descriptions establish what students can already choose. Demand for this combination remains a hypothesis.

### Possible users and validation

| User | What they want to do | What to check in a walkthrough |
| --- | --- | --- |
| Student starting an assignment | Commit to one block of focused work and see a result. | Can they create and start a quest without help, then explain what earned XP? |
| Student preparing for several exams | See how study time is split by subject over the week. | Can they find the relevant history entry and explain which subject received more time? |
| Friends studying toward separate goals | Compare progress with one another while keeping individual study details private. | In Phase 2, can they connect two test accounts, read the ranking, and identify exactly what friends can see? |

Record where participants hesitate, which tasks they complete unaided, and whether they would use FocusQuest for their next study session. Ask what they would choose today and why. The walkthrough is proposed research.

### Privacy and regulatory assessment

| Scope | Data and handling to assess |
| --- | --- |
| Phase 1 study flow | Quest titles, subject tags, session timestamps, outcomes, and personal XP stay on the device in the proposed design. Free text can identify people. Check platform backup behavior and use invented records in demos and tests. |
| Phase 2 Friends | The backend processes account identities, friend relationships, and the data needed to calculate shared XP. Friends see display identity and XP. Keep quest titles, subject tags, and personal history private. Decide retention, account deletion, and friend removal behavior before launch. |
| User research | If feedback can identify a participant, determine who handles it, why it is collected, who can access it, and when it will be deleted. |

GDPR applicability depends on actual processing. Review scope and personal data under Articles 2 and 4. Before collecting identifiable feedback or launching Phase 2 accounts, determine responsibilities and applicable obligations, including lawful basis and transparency. Use Article 5’s data minimisation and storage limitation principles to review data collection and retention. [EU GDPR, Articles 2, 4–6 and 13](https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX%3A32016R0679)

The stated purpose is study productivity and personal progress tracking. Under the intended-purpose definition in Article 2, the current scope has no identified medical-device purpose. Reassess if the purpose expands to include diagnostic or therapeutic claims. [EU Medical Device Regulation](https://eur-lex.europa.eu/eli/reg/2017/745/oj/eng)

## 2. Requirements

### Phase 1 functional requirements

- Create and manage quests with a title of up to 80 characters, a subject tag, an Easy, Medium, or Hard difficulty, and a duration. Initial duration examples are 15, 30, and 60 minutes.
- Run a countdown for the selected quest. Award XP based on difficulty and duration at completion. Save early cancellation as a failed session.
- Show total XP, level, progress toward the next level, streak, and simple achievement badges.
- Show newest-first session history and weekly study time by subject.
- Save quests, personal progression, and session history and restore them after closing and reopening the app.

### Phase 2 functional requirements

- Let students sign in for online features, add friends, and view their connections. Show the student and their friends ranked by XP.
- Synchronize eligible XP awards so friends can see the updated ranking. Count each award once.
- Use a functional API connection and authentication flow in the final submission, as required by the [course grading guide](https://mdaniolagh.github.io/multiplatform/resources/PROJECT_GRADING/). First verify whether the course API is available and suitable.

### Non-functional requirements

- Adapt to narrow phone screens without overflow.
- Dispose of controllers, timers, and listeners through their owners.
- In Phase 2, use an authenticated backend for Friends. Show loading and connection errors clearly, and restrict leaderboard data to the signed-in student and their current friends. Keep the study flow usable without signing in; the course API/authentication gate still applies to the final project.

The working proposals are: Riverpod and go_router; SQLite for personal records; no login for the offline study flow; course API as the first backend candidate; a timer that continues against its deadline while the app is away; and XP based on duration and difficulty. These choices were confirmed by Nicola on 2026-12-17 and still require agreement from both teammates. Exact duration choices, XP values, progression rules, lifecycle details, API availability, sign-in implementation, friend discovery, leaderboard rules, and sync behavior remain open. See [open questions](../internal_notes/open_questions.md).

## 3. Use cases and user journeys

| Use case | Student journey | Expected result |
| --- | --- | --- |
| Create and complete a study quest | In **Quests**, open **New Quest**, enter a title and subject, choose difficulty and a 30-minute duration, and save. Select the quest, start it in **Focus Timer**, and let it reach zero. Open **Profile & Stats**. | The quest is saved. The newest history entry is `Completed`, and total XP includes the award. Invalid titles show an error in the form so the student can fix them. |
| Stop an interrupted session | In **Focus Timer**, tap **Give Up** before the countdown ends. Open **Profile & Stats**. | The newest entry is `Failed` and XP stays the same. |
| Return to review study progress | After completing and saving a session, close the app. Reopen it, check the saved quest, then open **Profile & Stats** to review history, XP, and weekly study totals by subject. | Saved quests and results remain available and the profile reflects the restored history. See the [restart check](../../ARCHITECTURE.md#quality-and-tests). |
| Add a friend (Phase 2) | Sign in, open **Friends**, and complete the agreed discovery and connection flow. | Once the connection is active, both students see each other. The team still needs to choose how discovery and approval work. |
| Compete on XP (Phase 2) | Open the board with at least one connected friend, finish an eligible quest, and refresh after synchronization. | The board ranks the student and connected friends by XP. The session increases the ranking total once. Quest details stay private. If the board cannot load, show the connection error and a way to retry. |

The working Q-01 proposal is to continue against the saved deadline while the app is away and reconcile on return or relaunch. Both teammates must confirm the behavior, including the notification question, before implementation. See [Q-01](../internal_notes/open_questions.md#q-01-session-lifecycle).

## 4. App structure and state management

- **Quests** lists saved quests and opens the New Quest form.
- **Focus Timer** shows the selected quest, countdown, and **Start** and **Give Up** actions.
- **Profile & Stats** shows progression, weekly study time by subject, and session history.
- **Friends** (Phase 2) lets signed-in students add friends and compare XP on the leaderboard.

Quests, Focus Timer, and Profile & Stats use bottom navigation. The entry point for Friends is open. Reusable stateless widgets receive data and pass events through callbacks. The working state-management choice is Riverpod with hand-written providers; navigation uses go_router. Both choices remain subject to the teammate approval recorded in [ADR 002](../decision_records/002_riverpod_and_go_router.md). SQLite is the working local-storage choice, subject to target support and approval in [ADR 001](../decision_records/001_persistence_and_xp_sync.md). The [architecture](../../ARCHITECTURE.md) describes the client and backend responsibilities.

## 5. Team workflow and development plan

The team works in a shared GitHub repository. The planned workflow uses pull requests with teammate review before changes merge into protected `main`. GitHub Project columns are Backlog, Sprint Backlog, In Progress, In Review, and Done.

For coding assistant work, write acceptance criteria first, identify the files the assistant may edit, and review the diff manually before opening a pull request. See [AGENTS.md](../../AGENTS.md) and the [initial roadmap](initial_roadmap.md).

## 6. Testing plan

Run `flutter analyze` and `flutter test` for Flutter changes once the tests exist. For Phase 1, use unit tests for XP, level boundaries, and storage round trips, plus widget tests for the quest form and timer outcomes. Check persistence after restart and the layout on a narrow phone and, if supported, a resized desktop window. For Phase 2, test Friends states, friend visibility, ranking, XP synchronization with multiple accounts, and retry after a lost connection. See the [architecture test plan](../../ARCHITECTURE.md#quality-and-tests).
