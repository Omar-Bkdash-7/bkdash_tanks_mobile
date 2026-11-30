# ADR 004 — Money as Decimal value objects
**Status:** Proposed
## Context
Backend sends decimal strings with currency-specific scale.
## Decision
`Money/UnitPrice/Quantity/Rate` over `Decimal`; JSON strings; double banned; shared golden vectors with backend.
## Consequences
Converters in generated code; formatting centralised.
## Alternatives considered
double; integer minor units.
