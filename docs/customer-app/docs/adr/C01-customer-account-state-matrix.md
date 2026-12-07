# ADR C01 — Customer account-state matrix

**Status:** Accepted (2026-12-07), by C0.2.
**Evidence:** [`03-data-and-states.md`](../design/03-data-and-states.md#account-gate-matrix-c02-evidenced)
and [`verification/c0.2-verification.md`](../tasks/verification/c0.2-verification.md).

## Context

Registration creates the sales customer **asynchronously** from the identity
event, so right after verification `GET /me` may answer `customer: null`. A
customer can then be `PENDING_APPROVAL`, `ACTIVE`, `BLOCKED`, or a terminal
`MERGED` tombstone. Before C0.2 the app had routes for the gate but no rule for
choosing one, and the design table still carried “?” cells.

The backend now publishes the rule in one place: `provisioning` says whether the
sales record exists, and `customer.status` says whether it is usable. The
backend also executes the table (`me-state-matrix.spec.ts`) against the same
guards the gateway uses, so this is not a reading of prose.

## Decision

1. **The gate reads the pair, never one field.**
   - `provisioning=PENDING` with `customer=null` → **Preparing** (poll).
   - `READY` + `PENDING_APPROVAL` → **Pending**.
   - `READY` + `ACTIVE` → the signed-in **shell**.
   - `READY` + `BLOCKED` (or `MERGED`) → **Blocked**.

   `READY` does not mean usable, and `MERGED` is not a separate screen: it is a
   tombstone that refuses ordering exactly like `BLOCKED`.

2. **Reads are scoped, not gated.** Pending and blocked customers may read their
   own catalog, orders and statement. The app still routes them to the
   explanation screens, because ordering is closed and design/02 makes that the
   product answer; allowing browse-while-pending would be a UI decision, not a
   backend change, and C1.5 can add it.

3. **Only order creation needs `ACTIVE`.** Cancellation follows the order's own
   state. The app must not refuse to cancel because the customer is pending or
   blocked — the server is the authority and the order may still be
   cancellable.

4. **A scoped `404 not_found` is “not provisioned”, not an error.** While
   `customer=null`, every scoped read answers 404. The app keeps polling
   `GET /me` with backoff; it does not turn the 404 into a generic failure.
   Any other `/me` failure is a retryable account error, not a gate state.

5. **The app always sends an `Idempotency-Key` on writes.** The header is
   optional on `POST /me/orders` and required on
   `POST /me/orders/{id}/cancel`; the app sends one either way so a retry after
   a timeout replays the first intent. A new key is never generated for the same
   intent.

6. **Availability is information, not a promise.** The order starts
   `REQUESTED`/`PENDING` and inventory reserves afterwards (`APPLIED` /
   `FAILED`). The app shows the estimation disclaimers of design/02 and never
   blocks submission on an `available` figure it read some time ago.

## Consequences

- The redirect is a pure function of `(bootstrap, session, account)` and can be
  tested per state without a network or a widget.
- Every gate state has an explanation screen; no state falls through to the
  shell.
- Pending/blocked customers are not denied their own records; support can still
  answer “what do I owe?” while approval is pending.
- The app has one account-state reader (`GET /me`) rather than inferring the
  state from a refusal. A refusal is a symptom; the profile is the fact.
- `MERGED` needs no separate copy in v1; it shares the Blocked screen.

## Alternatives considered

- **Assume `ACTIVE` only.** Rejected: a self-registered customer starts
  `PENDING_APPROVAL`, and the app would show the shell to an account that cannot
  order.
- **Fold approval into `provisioning`.** Rejected by the backend: a blocked
  customer would look like a provisioning failure forever, and the app could
  never say “account suspended”.
- **Gate all reads.** Rejected: refusing a customer sight of their own orders is
  support load, not a security control.
- **Derive the state from the first refusal.** Rejected: the app would make a
  request it knows will fail just to learn a state `/me` already reports, and
  the refusal for a missing customer and a missing order is the same `404`.
