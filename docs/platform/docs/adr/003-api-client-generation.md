# ADR 003 — Generated API client over Dio
**Status:** Proposed (final choice after P2.1 spike)
## Context
144 routes; hand-written models would drift.
## Decision
Generate DTOs/services from the pinned OpenAPI (`contracts/openapi.json`, copied
from the backend by `tool/sync_contract.dart`); hand-written Dio interceptors and
a `BkdashApi` facade. Generator chosen by the spike criteria. The backend remains
the source of truth; the pinned copy is what CI can see.

Pinned for the hand-written stack: `dio 5.11.1` (SDK ≥2.18.0),
`freezed 4.0.3` / `json_serializable 6.15.2` / `build_runner 2.17.1` for the
models the generator does not own, `mocktail 1.0.5` for the Dio adapter tests.
The contract is generator-friendly: 144/144 operations carry an `operationId`, a
typed 2xx body and a shared `ErrorEnvelope`, and `x-permission` names the claim
each call needs.
## Consequences
Contract quality (P0.1) becomes the quality ceiling; generated code never edited.
## Alternatives considered
Hand-written client; GraphQL (n/a).
