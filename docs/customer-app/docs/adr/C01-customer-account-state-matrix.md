# ADR C01 — Customer account-state matrix
**Status:** Proposed — filled by C0.2
## Context
Provisioning is asynchronous and customers can be pending/blocked; behaviour per state was not verified.
## Decision
The gate logic follows the evidence table recorded by C0.2 (`03-data-and-states.md`).
## Consequences
Gates are testable and match the backend.
## Alternatives considered
Assume ACTIVE only.
