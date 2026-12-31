# 03 — Data and states

## Customer lifecycle (backend)
`PENDING_APPROVAL → ACTIVE ⇄ BLOCKED`, `MERGED` (terminal, staff action). Registration creates the sales customer **asynchronously** from an identity event, so right after verification `/me/*` may answer `not_found`.

## Order lifecycle
`REQUESTED` (customer) → `CONFIRMED` → `PARTIALLY_INVOICED` → `INVOICED`; or `REJECTED` (with reason) / `CANCELLED`. `DRAFT` is staff-only. `reservationStatus`: `NOT_REQUIRED`, `PENDING` (“Checking stock…”), `APPLIED` (“Stock reserved”), `FAILED` (“We will contact you about availability”).

## Account gate matrix (C0.2, evidenced)

The table is the frozen `/v1` contract, not an assumption. Its sources are the
pinned `contracts/openapi.json` (backend `28a350c`) operation descriptions, the
backend's executable matrix spec (`apps/gateway/src/sales/me-state-matrix.spec.ts`,
which drives the same two guards the controller uses), the backend's
`docs/api/openapi.md`, and the P0.5 verification record. The live suite in
`apps/customer/test/contract/` reproduces the walk against a gateway when
`CONTRACT_BASE_URL` is supplied.

| State (`GET /me`) | `GET /me/catalog` | `GET /me/orders` | `GET /me/orders/{id}` | `GET /me/statement` | `POST /me/orders` | `POST /me/orders/{id}/cancel` | App shows |
|---|---|---|---|---|---|---|---|
| not provisioned — `provisioning=PENDING`, `customer=null` | `404 not_found` | `404 not_found` | `404 not_found` | `404 not_found` | `404 not_found` | `404 not_found` | Preparing (poll with backoff) |
| `PENDING_APPROVAL` — `READY` | `200` | `200` | `200` for own, else `404 not_found` | `200` | `409 customer_inactive` | the order state decides (`409 not_cancellable` when terminal) | Pending |
| `ACTIVE` — `READY` | `200` | `200` | `200` for own, else `404 not_found` | `200` | `201` (`REQUESTED`) | the order state decides | Shell |
| `BLOCKED` (and the `MERGED` tombstone) — `READY` | `200` | `200` | `200` for own, else `404 not_found` | `200` | `409 customer_inactive` | the order state decides | Blocked |

Two rules produce the whole table:

- **Reads are scoped, not gated.** Every `/me/*` route except `GET /me` needs a
  customer to scope to and answers `404 not_found` without one. A pending or
  blocked customer still reads their own catalog, orders and statement —
  refusing that is support load, not a security control.
- **Placing an order needs an `ACTIVE` customer.** Anything else is
  `409 customer_inactive`. Cancelling an existing order is *not* gated on the
  customer: the order's own state decides.

`provisioning` answers one question only — does the sales record exist. It does
not fold in approval, so a blocked customer never looks like a provisioning
failure. `MERGED` is terminal and reads as `BLOCKED`.

### Idempotency on customer order writes

| Route | `Idempotency-Key` | Behaviour |
|---|---|---|
| `POST /me/orders` | optional (the app always sends one) | same key + same body replays the first order; a different body is `409 key_conflict`; an identical request still running is `409 request_in_progress` |
| `POST /me/orders/{id}/cancel` | **required** | missing or malformed is `400 header_validation`; idempotent on the key |
| auth routes | exempt | their answers carry a single-use credential; a replay is a credential leak |

A refused write releases its key, so the same key may be retried after the
client fixes the data. The app should never invent a new key for a retry of the
same intent.

### Availability and ordering out of stock

A catalog row carries `availability: { onHand, reserved, available }` as
decimal strings at **one unit**, plus the quantity `tiers`. `availability` is
`null` when inventory does not know that item (a stale price row); an inventory
outage is a `502`, never every row reported as zero — an outage must not look
like an empty shelf.

Stock is not a pre-condition of placing the order. `POST /me/orders` prices the
line and answers `201` with `status: REQUESTED` and
`reservationStatus: PENDING`; inventory reserves asynchronously and the order
then reads `APPLIED` or `FAILED`. `FAILED` is the customer-facing “we will
contact you about availability” state (design/02); the catalogue therefore
shows availability as information, and the app never promises stock.

## Local data
| Data | Store | Rule |
|---|---|---|
| Session | secure storage | platform `auth` package |
| Cart | Drift/prefs, key = user id | one line per item; a currency switch replaces each line snapshot with the selected currency's catalogue row (official rate, server-converted); cleared on logout and after 201 |
| Catalogue cache | Drift, TTL 10 min | per currency; stale-while-revalidate; “updated hh:mm” |
| Orders (last page) | Drift | instant reopen; refresh on open |
| Preferences | prefs | language, theme, onboarding seen |
No PII beyond name/phone/email already shown on screen; purge everything on logout (ADR-005).
