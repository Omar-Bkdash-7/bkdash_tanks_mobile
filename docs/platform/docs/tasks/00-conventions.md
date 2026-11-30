# Conventions (all three kits)

## Task format
```
### <ID> — Title
**Depends on:** IDs | —
**Build:** bullets
**Verify:** observable checks (commands, tests, evidence)
**Design:** link to the design section
```

## Definition of Done (every task)
1. `dart format --set-exit-code .` and `flutter analyze --fatal-infos` are clean; boundary check passes.
2. Tests added for new logic; goldens for new shared widgets/screens (ar-RTL, en-LTR, 1.0×/1.3×); coverage gate not lowered.
3. No `double` for money/quantity; no `print`; no hard-coded user strings (ARB) or colours/sizes outside tokens.
4. Accessibility: semantic labels, ≥ 48 dp targets, no overflow at 1.3× text.
5. API usage only through the generated client; if the contract is insufficient, stop and open/extend a P0 task.
6. State-changing calls use `Idempotency-Key`; document edits send `version`; sagas show `ProcessingBanner`.
7. Permissions: UI gated by claims **and** 403 handled gracefully.
8. No secrets/PII in code, logs, goldens or fixtures.
9. New decision → ADR in `docs/adr/`; deviation from design → update the design file in the same PR.
10. Verification record `docs/tasks/verification/<id>-verification.md`: commands run, results, screenshots/goldens, deviations, open questions.
11. PR title `type(scope): summary (<ID>)`, one task per PR, squash merge.

## Rules for the AI assistant
Read the task, its design section and its dependencies first. Do not invent endpoints, fields or permissions; list unknowns as questions. Do not add packages without an ADR. Do not touch generated files by hand. Do not start a task whose dependencies are unmet. Stop and report when the contract and the design disagree.

## Naming
Task IDs are unique across kits: `P*` platform, `C*` customer, `S*` staff. Branches `feat/<id>-slug`. ADRs `NNN-slug.md` numbered per kit prefix (platform 001–, customer C01–, staff S01–).
