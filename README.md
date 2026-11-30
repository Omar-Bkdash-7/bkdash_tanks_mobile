# Bkdash Mobile — Implementation Plan Kit

Plan for the Flutter apps that sit on top of the Bkdash backend (NestJS, ~144 gateway routes, passwordless OTP auth, dual currency SYP/USD). It uses the same method that built the backend: **design → tasks → one task per PR → verification record**.

This folder is the root of the Flutter workspace. The backend it targets is the sibling repository `../bkdash_backend`; its frozen contract is `../bkdash_backend/docs/openapi/openapi.json` and its error catalogue is `../bkdash_backend/docs/openapi/error-codes.json`.

## Structure

| Folder | What it is | When |
|---|---|---|
| `docs/platform/` | Backend readiness gate (P0), workspace/tooling/core (P1), API client, auth, design system, release plumbing (P2). Shared by both apps. | First |
| `docs/customer-app/` | Wholesale **customer** app: register/login by OTP, catalog with the customer's prices, orders, statement. Milestones C0–C5. | After P2 |
| `docs/staff-app/` | **Staff/admin** app, permission-driven: dashboard, sales, payments, inventory, procurement, production, HR/payroll, finance, user admin. Milestones S0–S9. | After P2 |

Each folder is self-contained (`docs/design`, `docs/tasks`, `docs/adr`). Task IDs are globally unique (`P*`, `C*`, `S*`), so cross-folder dependencies are written as plain IDs (e.g. `Depends on: P2.4`). `docs/platform/.kiro/steering` and `docs/platform/docs/prompts` apply to the whole repository.

The Flutter code itself is created by P1.1–P1.2 at the root of this folder, next to `docs/`: `apps/customer`, `apps/staff`, `packages/*` (Dart pub workspace).

## Why one workspace and two apps
Two separate apps is the right product split (different audiences, store listings, release cadence and security posture). But both need the same auth/token refresh, HTTP stack, money types, error mapping, localisation and design system. Duplicating them in two projects doubles maintenance and lets the apps drift in the riskiest code (money and tokens). So the shared foundation is planned once (in `docs/platform`) and built as packages in one **monorepo** (Dart pub workspace): `apps/customer`, `apps/staff`, `packages/*`. If you prefer two fully independent repositories, publish the packages privately and keep the same plans; only the dependency declarations change (ADR-001).

## Execution order
1. **P0** (backend gate) in the backend repository (`../bkdash_backend`). P0.1–P0.4 must pass before P2.1; P0.5 and P0.9 before the customer app’s C0.2.
2. **P1 → P2** (workspace, core, client, auth, design system).
3. **Walking skeleton** (end-to-end value early): `S0` + `S2.1–S2.4` (staff can approve customers and handle orders) in parallel with `C0–C3` (customer can order). Then continue by value in the exact order given in `docs/staff-app/docs/tasks/README.md`; customer C4–C5 in parallel.
4. Release each app on its own schedule (C5, S9).

## How to work one task
Open the task, paste `docs/platform/docs/prompts/task-prompt.md` filled with the task ID into your AI assistant, review the PR against the Definition of Done in `docs/tasks/00-conventions.md`, write `docs/tasks/verification/<id>-verification.md`, merge. One task = one PR. Never batch tasks.

## Ground rules (full text in each `00-conventions.md`)
- The OpenAPI contract is the only source of API truth; the client is generated, never hand-edited. If the API is insufficient, open a backend task — do not work around it in the app.
- Money and quantities are decimal **strings** end to end; never `double`.
- Every state-changing call carries an `Idempotency-Key`; every document edit carries its `version`.
- Arabic (RTL) is the default locale; English must also work.
- Permissions in the JWT drive the UI, the server remains the authority.

## What this kit does NOT claim
- No Flutter SDK was available while writing: nothing here was compiled or run. Package versions are **not pinned** — P1.1 pins them after checking pub.dev (Flutter 3.50 / Dart 3.14 were current at the time of writing).
- Backend behaviours marked **“to confirm”** are deliberately left as spike tasks (C0.2, S-tasks “Verify against staging”) instead of being guessed.
- Regional availability of Google/Apple services and store accounts is a business decision to settle early (ADR-006).
