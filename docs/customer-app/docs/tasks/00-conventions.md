# Conventions
Identical to `platform/docs/tasks/00-conventions.md` (task format, Definition of Done, rules for the AI assistant, naming). Customer-specific rules:
- The order body is **whitelisted** (`02-flows-and-screens.md`): never send prices, discounts, fees, tax, fx rate or internal notes.
- Totals shown before confirmation are labelled estimates.
- Cart and caches are per user and purged on logout.
- Account-state behaviour must come from the evidence in the C0.2 state matrix, not from assumptions.
