# ADR C02 — Local cart with estimated prices
**Status:** Proposed
## Context
Server is authoritative for prices; the customer needs a running estimate.
## Decision
Cart persisted locally per user as one line per item; switching currency revalidates every line against `GET /me/catalog?currency=...`, so the server's official-rate conversion reprices the same items rather than hiding them. Totals are tier-based estimates labelled as such; the order body carries no prices.
## Consequences
Revalidate on open, on a currency switch and at checkout; a moved price, an unavailable item or a failed read is shown, never hidden.
## Alternatives considered
Server-side cart (no backend support).
