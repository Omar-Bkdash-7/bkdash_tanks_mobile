# ADR 007 — Arabic default and explicit numeral setting
**Status:** Proposed
## Context
ICU/platform defaults for Arabic digits vary.
## Decision
Arabic UI by default, English supported; numerals (Western default, Eastern Arabic optional) applied only by `MoneyFormatter`.
## Consequences
No direct `NumberFormat` calls in features.
## Alternatives considered
Locale-default digits.
