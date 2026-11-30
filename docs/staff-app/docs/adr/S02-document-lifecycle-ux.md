# ADR S02 — Document lifecycle UX: sagas, idempotency, conflicts
**Status:** Proposed
## Context
Confirmations are asynchronous; money postings must not duplicate; edits use optimistic versions.
## Decision
ProcessingBanner polling policy, IdempotentButton + pending-submission tray, VersionConflictSheet as shared components (S0.4).
## Consequences
Consistent behaviour across modules; more shared code to test.
## Alternatives considered
Per-screen ad-hoc handling.
