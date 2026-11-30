# ADR 005 — Online-first with cached reads
**Status:** Proposed
## Context
Financial correctness outweighs offline convenience; connectivity is usually available.
## Decision
Cache reference data (Drift, SWR); drafts stored locally; money postings online-only with a pending-submission tray; PII in the cache is encrypted or not cached.
## Consequences
No offline sync engine in v1; revisit per feature with evidence.
## Alternatives considered
Full offline queue; no cache.
