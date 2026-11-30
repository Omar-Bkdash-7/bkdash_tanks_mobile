# 03 — Data and states

## Customer lifecycle (backend)
`PENDING_APPROVAL → ACTIVE ⇄ BLOCKED`, `MERGED` (terminal, staff action). Registration creates the sales customer **asynchronously** from an identity event, so right after verification `/me/*` may answer `not_found`.

## Order lifecycle
`REQUESTED` (customer) → `CONFIRMED` → `PARTIALLY_INVOICED` → `INVOICED`; or `REJECTED` (with reason) / `CANCELLED`. `DRAFT` is staff-only. `reservationStatus`: `NOT_REQUIRED`, `PENDING` (“Checking stock…”), `APPLIED` (“Stock reserved”), `FAILED` (“We will contact you about availability”).

## Account gate matrix (**to confirm in C0.2**, then replace this table with evidence)
| State | `/me/catalog` | `/me/orders` GET | `/me/orders` POST | `/me/statement` | UI |
|---|---|---|---|---|---|
| Not provisioned | ? | ? | ? | ? | Preparing |
| `PENDING_APPROVAL` | ? | ? | ? | ? | Pending (browse allowed?) |
| `ACTIVE` | ✓ | ✓ | ✓ | ✓ | Shell |
| `BLOCKED` | ? | ? | ? | ? | Blocked |

## Local data
| Data | Store | Rule |
|---|---|---|
| Session | secure storage | platform `auth` package |
| Cart | Drift/prefs, key = user id + currency | cleared on logout and after 201 |
| Catalogue cache | Drift, TTL 10 min | per currency; stale-while-revalidate; “updated hh:mm” |
| Orders (last page) | Drift | instant reopen; refresh on open |
| Preferences | prefs | language, numerals |
No PII beyond name/phone/email already shown on screen; purge everything on logout (ADR-005).
