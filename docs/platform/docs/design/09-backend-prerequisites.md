# 09 — Backend prerequisites (the P0 gate)

A mobile client is only as good as the contract it is generated from. These items were found while reviewing the backend (`origin/main`, M7.5). The owner reported the earlier findings as resolved; each row therefore becomes a **verifiable gate** (task P0.x). If a gate already passes, record the evidence and move on.

| Gate | Finding that motivates it | Needed by | Blocking? |
|---|---|---|---|
| P0.1 Contract | Committed `openapi.json` documented 18 of ~140 operations, hand-written; 14 of 23 `@ApiBody` were bare `{type:'object'}`; docs said money = integer minor units while validators accept decimal strings; contract-diff script/workflow were broken and untracked | P2.1 | **Yes** |
| P0.2 Error codes | `throwRefusal` sets no `code`; business reason only inside an English `message`; validation 400 vs business 422 inconsistent | P2.3, every feature | **Yes** |
| P0.3 FX routes | `rates:write` unused in the gateway; no `GET/POST` exchange-rate route although finance has the RPC | P1.5, S3.1, S8.3–S8.4 | **Yes** for money flows |
| P0.4 Config | Currencies/decimals/timezone/OTP timing live only in backend config; no min-app-version | P1.3, P1.5, P2.8 | **Yes** |
| P0.5 Customer hardening | `POST /me/orders` guards only `unitPrice`; `fxRate`, `orderDate`, `discountAmount`, `taxAmount`, `deliveryFee`, `internalNote` and line `discountAmount` are passed through to the order service as sent. Customer lifecycle (async provisioning, pending approval) is undocumented | C0.2, C3.3 | **Yes** for the customer app |
| P0.6 Read models | No list routes for expenses and transfers (only create/get by id), no receivable-aging/credit-exposure route, no barcode filter, no customer-facing invoices/payments | S2, S4 | No (improves UX) |
| P0.7 Push | Notifications are e-mail only; no device registry | C4.3, S1.2 | No (deferred) |
| P0.8 Account deletion | None; required by stores for apps that create accounts | C4.4, C5.5 | Before store release |
| P0.9 Staging | Mobile needs a reachable HTTPS environment, seeded data, per-role accounts and a deterministic OTP path for testers/reviewers | C0.2, all integration tests | **Yes** |

## Acceptance principles
- Each gate ends with an automated backend test (e2e or CI check) — not a manual claim.
- Backend changes follow the backend repository’s own conventions (ADR, verification record, design update).
- The generated OpenAPI is committed in a **git-tracked** path; the contract gate must fail on a breaking change (verify by removing a field on purpose).
- No gate widens permissions; new routes use existing permissions unless the backend design says otherwise.

## Deferred (not in v1, documented so nobody builds around them)
Audit-log viewer (`audit:read` has no route) · customer online payments · image upload for items · WebSocket/SSE (polling is used) · multi-warehouse UI beyond what the contract exposes.
