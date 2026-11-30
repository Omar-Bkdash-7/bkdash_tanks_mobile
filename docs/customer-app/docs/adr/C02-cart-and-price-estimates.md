# ADR C02 — Local cart with estimated prices
**Status:** Proposed
## Context
Server is authoritative for prices; the customer needs a running estimate.
## Decision
Cart persisted locally per user and currency; totals are tier-based estimates labelled as such; the order body carries no prices.
## Consequences
Revalidate on open and at checkout; mismatches are shown, never hidden.
## Alternatives considered
Server-side cart (no backend support).
