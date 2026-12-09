# 01 — Summary, decisions, risks

## Goal
Two production-grade Android apps on the existing Bkdash backend (iOS is out of scope: it needs a macOS host we do not have):
- **Customer app** — wholesale customers self-register, see *their* prices and availability, place orders, read their account statement.
- **Staff app** — owner/admin and staff run daily operations from the phone, limited by permissions.

## Scope
In: Android, Arabic (default) + English, online-first with cached reference data, shared packages, CI/CD, internal and store distribution.
Out (v1): web/desktop, offline financial writes, online payments, hardware printing, analytics SDKs, push notifications (planned behind P0.7).

## Locked decisions
| # | Decision | Why | Rejected |
|---|---|---|---|
| D1 | Two apps + shared packages in **one monorepo** | Different audiences/stores, one copy of auth/money/HTTP | One app with role switch (bloat, risky review); two repos (code drift) |
| D2 | **Dart pub workspace** (Melos only if scripts need it) | Native tooling, single resolution | Path deps by hand |
| D3 | Flutter pinned to 3.47.9 / Dart 3.13.7 (`.fvmrc`, ADR-001) | Reproducible builds | `latest` |
| D4 | Official Flutter app architecture: View + ViewModel, Repository + Service, optional domain layer | Maintained guidance, testable | Ad-hoc setState/service locators |
| D5 | **Riverpod** (`Notifier`/`AsyncNotifier`), no Riverpod codegen; `freezed`/`json_serializable` only where needed | Compile-safe DI + state, small surface | BLoC (more boilerplate for solo dev), GetX |
| D6 | **go_router** with guards for auth, account state, permission | Declarative deep links | Navigator 1.0 |
| D7 | **Dio** + OpenAPI-**generated** DTO/client + hand-written interceptors | Contract-first, no drift | Hand-written models |
| D8 | Money = `Decimal` value objects, JSON strings, never `double` | Backend uses decimal strings | double/int minor units |
| D9 | Secrets in `flutter_secure_storage`; reference data in Drift (SQLite) | Platform keystores | SharedPreferences for tokens |
| D10 | ARB l10n, first launch follows the device language, RTL-safe widgets, Latin digits always | Business language | Hard-coded strings |
| D11 | Pluggable crash reporting + logging with redaction; correlation id shown as “support code” | Support without PII | Vendor-locked SDK calls in features |
| D12 | Config by `--dart-define-from-file` (dev/staging/prod), runtime values from `GET /v1/config` | No secrets in repo | Hard-coded URLs |
| D13 | Backend gate (P0) before client generation | Client quality = contract quality | Generating from a partial contract |

## Assumptions (verify, do not guess)
A1 Backend is the single source of truth; the apps never compute authoritative prices, totals or stock.
A2 Factory timezone defaults to `Asia/Damascus`; all *business dates* are factory-local, never device-local.
A3 Previous review findings are fixed; P0 turns them into verifiable gates.
A4 A staging backend with seeded data and per-role test accounts exists (P0.9).
A5 Exact DTO field names come from the generated client; docs only name fields already seen in the backend contracts.

## Risks
| # | Risk | Mitigation |
|---|---|---|
| R1 | Contract drift between backend and apps | Generated client; CI diff of `openapi.json`; contract tests (P0.1, P2.1) |
| R2 | Money/rounding bugs | `Money` types, shared golden vectors with backend, `double` banned (P1.5) |
| R3 | Refresh-token rotation races log users out | Single-flight refresh, atomic persistence, concurrency tests (P2.4) |
| R4 | Distribution/regional availability of Google/Apple services and crash/push vendors | Decide early (ADR-006); keep vendors behind interfaces; push optional |
| R5 | Slow saga confirmations (invoice, purchase, production) feel broken | `ProcessingBanner`, polling policy, retry endpoints (S0.4) |
| R6 | Staff app size (~125 routes) | Module registry, milestone slicing, per-module acceptance |
| R7 | Low-end device performance | Budgets in `07`, profile-mode checks, list rules |
| R8 | AI-agent drift from the plan | Conventions, DoD, verification records, one task per PR |

## Success criteria
Customer places an order that staff confirms, end to end, on staging (walking skeleton); crash-free sessions ≥ 99.5 % in pilot; zero money-format defects in contract tests; cold start and scroll budgets in `07` met; every task has a verification record.
