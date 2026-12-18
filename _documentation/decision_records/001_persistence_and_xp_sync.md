# ADR 001 – Persistence and leaderboard XP synchronization

**Status** — Proposed; SQLite is the working choice confirmed by Nicola on 2026-12-17, pending agreement by both teammates.

**Decision owners** — FocusQuest team

**Target review · 2026-12-18** — George selected Android, iOS and web. The [sqflite platform table](https://pub.dev/packages/sqflite) lists native Android and iOS support. Its [experimental web adapter](https://pub.dev/packages/sqflite_common_ffi_web) requires a WebAssembly binary and a worker and stores data in IndexedDB. Verify migrations, restart recovery and duplicate writes on each target before accepting this decision. The Stage 1 preview uses in-memory repositories.

**Related questions** — [Q-05 and Q-08 through Q-12](../internal_notes/open_questions.md)

## Context

Phase 1 must restore personal quests, session history, and XP after restart. Phase 2 adds friend connections and a shared XP leaderboard with a backend source of truth.

## Options

| Device storage option | Benefits | Costs and constraints |
| --- | --- | --- |
| SharedPreferences with a JSON snapshot | A small implementation for a small dataset. Quests and finalized sessions can be stored together. | Updates rewrite the snapshot. The team owns schema versioning, decoding, write coordination, and invalid-data recovery. Verify durability guarantees before relying on this option for progress. |
| SQLite | Stores quests and sessions individually, supports sorting and filtering, and can enforce a unique session ID. | Requires a schema, migrations, and a compatible Flutter integration on every confirmed target. |

For Phase 2, compare managed authentication and data storage with a small custom API and database. A managed service reduces infrastructure work if it can enforce friend visibility and trusted XP writes. A custom API gives the team direct control over account and award logic and adds deployment and maintenance work. Confirm target support and the ability to test multiple identities before choosing.

## Proposed decision

For Phase 1, keep personal quests and study history on the device. The current working choice is SQLite, provided a compatible integration is available for every confirmed target. Do not add the package until the team accepts this ADR and confirms its targets. If compatibility fails, compare the snapshot option against the same durability and retry requirements.

For online features, first verify whether the course API supports the required authentication, friend visibility, and trusted leaderboard award rules. The course API is the current first candidate, not a confirmed service. Keep the study flow usable without sign-in or a network. Keep the backend authoritative for shared friend connections and leaderboard awards. Store each qualifying award once per authenticated account and session ID. Confirm target support, leaderboard rules, and whether Phase 1 XP can carry over before selecting the service and sign-in approach. Limit backend data to the fields needed to apply those rules. The board exposes display identity and XP to current friends.

## Consequences

The app needs a local data component and a versioned format in Phase 1. Retries preserve the session ID and outcome. For Phase 2, define how the UI handles pending or rejected XP submissions and lost connections. Agree on account and friendship removal, retention, and how local records are isolated on a shared device.

## Verification

### Phase 1

- Create a quest, complete a session, and restart. Confirm that the quest, history, and XP are restored.
- Finalize the same session ID twice. Confirm one result and one award.
- Give up and restart. Confirm that the failed result is restored with zero XP.
- Simulate a save error and retry with the same ID. Confirm the expected result exists once, including when the first write committed before returning an error.

### Phase 2

- Connect two accounts and verify that each sees the other’s shared XP and that an unconnected account cannot see those entries.
- Retry an XP submission after a lost response. Confirm the board counts one award. Verify a failed session adds zero leaderboard XP.
- Inspect the leaderboard response for display identity and XP. Verify that quest titles, subject tags, and session history are private.
