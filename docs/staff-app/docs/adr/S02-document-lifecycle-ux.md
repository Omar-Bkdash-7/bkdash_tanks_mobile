# ADR S02 — Document lifecycle UX: sagas, idempotency and conflicts

**Status:** Proposed — the decision is not implemented. S0.4 has not started;
none of the named components exist yet.
**Date:** 2026-12-09 (reviewed; awaiting S0.4).
**Evidence:** [`design/08`](../design/08-admin-ux-patterns.md). The verification
record will be written with S0.4.

## Context

Most staff documents are not a single request. A confirmation may run an
asynchronous saga (reserve stock, post a payment, emit a production effect), so
the screen has to show progress and a terminal outcome without letting the user
submit twice. Money postings must not duplicate when a timeout hides the answer,
and concurrent editors must not silently overwrite each other. The backend
already exposes `version` for edits, `Idempotency-Key` for state-changing
calls, saga status fields, `409` version conflicts and `FAILED` inventory
effects that can be resent.

Without shared components every module invents its own spinner, retry and
conflict copy. That is how a duplicate payment or a silent overwrite ships.

## Decision

1. **One document frame.** `DocumentScaffold` owns the common anatomy: document
   number, status chip, `version`, currency/FX strip, lines, totals and an
   actions bar. Actions depend on the document status and the current claims.
   Drafts are editable; confirmed documents are read-only except the
   transitions the server allows.
2. **One saga surface.** `ProcessingBanner` polls the document until a terminal
   status with design/08's policy: 1.5 s first interval, growing to 5 s, 60 s
   cap. After the cap it says the check is still running and keeps a background
   check while the screen is open; a manual refresh is always available.
   `FAILED` offers retry/resend only when the backend offers it. No second
   submit is possible while processing.
3. **One idempotency primitive.** `IdempotentButton` creates one key per user
   intent, disables while the request is in flight and reuses the key on retry.
   An unresolved money posting is stored in the persisted
   `PendingSubmissionsTray` with check-status, retry-with-same-key and
   discard-after-verifying. A badge on More shows unresolved items.
4. **One conflict flow.** `VersionConflictSheet` on `409` says the document
   changed, reloads the server version and re-applies local edits where they
   still apply. It never blind-overwrites and never silently discards the
   user's work.
5. **One destructive-action gate.** `ReasonDialog` requires a minimum reason for
   cancel, void, reject, reverse, merge, pay and approve, then a final
   confirmation; the action sends the reason and an `Idempotency-Key`.
6. **One money section.** `TwoCurrencySection` renders the base/secondary
   picker, prefilled editable `fxRate` (only when the claim allows it), the
   base-equivalent total and the deviation warning.
7. **One list.** `PagedList` provides the 350 ms debounced search, filter chips,
   offset paging, empty/error/forbidden states, pull-to-refresh and skeleton
   rows. Modules do not build their own paging state machine.
8. **The line editor is shared.** Item picker, quantity (a `Quantity`, ≤ 3 dp),
   price (`Money`, never `double`) and the computed line total are one editor
   used by every document that has lines.

## Consequences

- Every module behaves the same for the hard cases: async confirmation,
  duplicate risk and concurrent edits.
- The shared components need their own tests and goldens (ar-RTL/en-LTR,
  1.0×/1.3×) before the first module relies on them; S0.4 owns that cost.
- A document screen becomes composition, not a bespoke state machine, which
  lowers the chance that one module forgets the key or the reason.
- Persisted pending submissions introduce a small local store and a badge that
  must survive a restart; discarding is only offered after a status check.
- The 60 s polling cap is a product decision: after it the screen says so
  rather than spinning forever, and the background check continues.
- A `409` is recoverable rather than fatal; the user may still lose a local
  edit that no longer applies, and the sheet must say which one.

## Alternatives considered

- **Per-screen ad-hoc handling.** Rejected: the failure modes repeat in every
  module and the copy, backoff and key rules drift.
- **Optimistic UI with no polling.** Rejected: the backend is asynchronous; the
  app would show a success it does not know.
- **Disable retry after a timeout.** Rejected: the user must be able to resolve
  an unknown outcome, and the backend already supports the same key.
- **Server-side cart-like draft state.** No endpoint supports it, and drafts are
  local by design in v1.
- **A generic form framework.** Rejected: the document anatomy is narrower and
  can be composed from the design system without a second abstraction layer.
