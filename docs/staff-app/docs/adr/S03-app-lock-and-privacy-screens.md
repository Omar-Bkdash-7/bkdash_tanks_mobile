# ADR S03 — App lock and privacy screens
**Status:** Proposed
## Context
Staff phones are shared/lost; payroll and payments are sensitive.
## Decision
Biometric/device-credential lock with timeouts, privacy blur on iOS, FLAG_SECURE on sensitive Android screens via a minimal platform channel.
## Consequences
Some friction; configurable timeout.
## Alternatives considered
Unmaintained screenshot plugins; no lock.
