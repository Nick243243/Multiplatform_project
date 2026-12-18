# ADR 003 · Online accounts, Friends and shared XP

Accepted for issue #9 on 2026-12-18 by George. This covers Q-06 through Q-12.

The [course reference service](https://mdaniolagh.github.io/multiplatform/mood-tracker-api/) provides authentication and mood records. Friends and one-time XP awards need additional server operations. The [course grading guide](https://mdaniolagh.github.io/multiplatform/resources/PROJECT_GRADING/) allows a custom backend. A managed service would require a hosted project and access rules. Use a local Node.js service with built-in SQLite and crypto to keep the demo reproducible. Flutter uses the approved `http` package.

- Authenticate by username and password. Store salted password hashes and hashed expiring tokens on the server. Keep the bearer token in memory on the device. Sign out locally even when the network is down. Revoke the server token when reachable.
- Keep the existing guest database. Each account has a separate local database keyed by its random server ID. Sign in again after relaunch to reopen it. Personal records stay on the device. Signing out hides them and keeps pending awards with their owner. Account deletion and a retention schedule are deferred until before public deployment.
- Invite by exact username. Require acceptance. Declining, removing or blocking ends access. Rank self and current friends by all-time shared XP with usernames breaking ties. Refresh after changes and on request.
- Only timers registered with the server at start can earn shared XP. Guest and offline starts earn personal XP only. The server validates allowed settings, prevents overlapping starts and checks its own deadline. A completed timer earns 1, 2 or 3 XP per scheduled minute. Give Up earns zero. A session ID has one owner and one immutable result.
- Save eligible outcomes with the local history transaction. Retry after network loss on refresh, resume and sign-in. Send only the session ID, duration, difficulty and outcome across the timer operations. Keep titles, subjects and individual study history private.
