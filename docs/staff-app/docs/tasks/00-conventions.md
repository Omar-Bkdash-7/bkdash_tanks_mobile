# Conventions
Identical to `platform/docs/tasks/00-conventions.md`. Staff-specific rules:
- Every screen and action declares the permission(s) it needs; hidden when absent **and** 403 handled.
- Destructive or irreversible actions (cancel, void, reject, reverse, merge, pay, approve) require a reason dialog and a final confirmation, and send an `Idempotency-Key`.
- Cost fields render only with `costs:read`.
- Sensitive screens (payroll, payments, statements) enable the privacy-screen policy.
- “Verify against staging” means an integration test or recorded manual run with a role-appropriate test account; unknown backend behaviour is documented in the verification record, not guessed.
