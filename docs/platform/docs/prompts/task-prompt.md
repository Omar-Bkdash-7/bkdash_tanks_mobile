# Prompt — execute one task

Paste into your AI assistant, replacing `<ID>` and the kit folder.

```
You are implementing task <ID> of the Bkdash mobile plan.

1. Read, in order: docs/tasks/00-conventions.md; the task <ID> in its milestone file; the design section it links to; the tasks listed in "Depends on" (confirm they are merged).
2. Restate the task in your own words and list unknowns/questions. Do not invent endpoints, fields, permissions or package versions. If the OpenAPI contract is insufficient, stop and propose a P0 task instead of working around it.
3. Plan the change (files, tests) and wait for my approval if the plan touches more than the task asks.
4. Implement only task <ID>. Follow the Definition of Done. Use the generated API client, Money types, the design-system components and ARB strings.
5. Run: dart format --set-exit-code ., flutter analyze --fatal-infos, the boundary check, and the tests for the touched packages (goldens included). Report real output.
6. Write docs/tasks/verification/<id>-verification.md (commands, results, evidence, deviations, open questions). Update the design file if you deviated. Add an ADR for any new decision.
7. Propose the PR title: type(scope): summary (<ID>).
```

## Review prompt (second pass)
```
Review the PR for task <ID> against its Verify section and the Definition of Done. List violations by severity. Check specifically: double used for money, missing Idempotency-Key/version, hard-coded strings or colours, RTL issues, unhandled 403/409/429, secrets/PII in logs or fixtures, generated files edited by hand.
```
