# ADR C03 — Notifications strategy
**Status:** Proposed
## Context
Backend notifications are e-mail only; push needs P0.7 and vendor availability (platform ADR-006).
## Decision
v1 uses in-app status badges; push is a feature-flagged add-on.
## Consequences
No dependency on Google services for v1.
## Alternatives considered
Polling in background (battery, platform limits).
