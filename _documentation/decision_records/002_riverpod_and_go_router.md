# ADR 002: Riverpod and go_router

Status: Proposed (2026-12-15). Nicola confirmed this as the working choice on 2026-12-17; it becomes accepted when both teammates agree.

## Context
The course asks teams to keep shared data in Riverpod providers behind a repository, to route with go_router using stable IDs and a not-found view, and to keep form input local. The earlier plan used ChangeNotifier and Provider.

## Decision
Use `flutter_riverpod` and `go_router`. Providers are declared by hand, without code generation. This replaces ChangeNotifier and Provider in the product record and in earlier notes.

## Consequences
The Sprint 3 backend can be added behind the same repositories, with an `AsyncNotifier` covering loading, data, empty and error states. Keep form inputs local to their screens and use repository interfaces for data access. The product record and mobile-architect role instructions must use this decision consistently. Do not treat the ADR as accepted until both teammates agree.
