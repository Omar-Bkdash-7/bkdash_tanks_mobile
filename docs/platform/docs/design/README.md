# Platform design — index

| File | Content |
|---|---|
| `01-summary.md` | Scope, locked decisions D1–D13, assumptions, risks, success criteria |
| `02-architecture.md` | Monorepo layout, packages, dependency rules, layers, state, navigation, errors |
| `03-api-contract.md` | Where the contract lives (`openapi.json`), the client-facing conventions it does not express, and the current backend gaps |
| `04-auth-security.md` | Sessions, token refresh, device security, threat model, MASVS-lite checklist |
| `05-money-i18n.md` | Money/quantity types, dual currency, formatting, RTL, numerals |
| `06-design-system.md` | Tokens, components, states, accessibility, adaptive layout |
| `07-data-offline-performance.md` | Caching, offline policy, pagination, performance budgets |
| `08-quality-ci-release.md` | Test strategy, CI, flavors, signing, release, store compliance |
| `09-backend-prerequisites.md` | The P0 gate: what the backend must provide, with acceptance tests |

Read order: 01 → 02 → 03 → 09, then the rest as tasks reference them.
