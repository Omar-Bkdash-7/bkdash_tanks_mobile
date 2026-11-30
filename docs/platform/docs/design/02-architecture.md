# 02 — Architecture

## Repository layout (monorepo, pub workspace)
```
bkdash_mobile/
├── pubspec.yaml                 # workspace root
├── apps/
│   ├── customer/                # lib/{app,features,bootstrap}
│   └── staff/
├── packages/
│   ├── core/                    # failures, clock, ids, logging, permissions, Paged<T> (pure Dart)
│   ├── money/                   # Money, Quantity, UnitPrice, Rate (pure Dart, decimal)
│   ├── l10n/                    # ARB, formatters, error-message resolver
│   ├── api_client/              # generated DTOs/services + Dio stack + BkdashApi facade
│   ├── auth/                    # session, OTP flows, token store, permissions helper
│   ├── design_system/           # tokens, theme, components (+ example gallery)
│   ├── data_cache/              # Drift DB + cache policies
│   ├── observability/           # logger sinks, crash reporter interface
│   └── testing/                 # fakes, fixtures, pump/golden helpers
├── config/{dev,staging,prod}.json
├── tool/                        # gen_api.sh, check_boundaries.dart
└── docs/{platform,customer-app,staff-app}
```

## Dependency rules (enforced by `tool/check_boundaries.dart` in CI)
| Package | May depend on |
|---|---|
| `core`, `money` | nothing (pure Dart) |
| `l10n`, `observability` | `core`, `money` |
| `api_client` | `core`, `money`, `observability` |
| `auth` | `core`, `api_client`, `observability` |
| `data_cache` | `core`, `money` |
| `design_system` | `core`, `money`, `l10n` |
| `testing` | any package (test only) |
| `apps/*` | any package; **apps never depend on each other**; features never import another feature’s `data/` |

## Inside an app: feature-first, layered
```
lib/features/<feature>/
├── data/          # repository impl (uses api_client/data_cache), mappers
├── domain/        # entities, use-cases only when logic is shared or non-trivial
└── presentation/  # screens, widgets, view-models (Notifiers), providers.dart
```
Rules: widgets contain no business logic; view-models never touch Dio; repositories are the only users of `api_client`; entities are immutable; mapping DTO → entity happens in the repository for money-bearing or state-machine types, simple read models may use DTOs directly (decide per feature in its task).

## State and DI
- Riverpod providers are the DI container; `ProviderScope` overrides in tests.
- `AsyncNotifier` per screen/use-case; `ref.watch(provider.select(...))` to limit rebuilds; `autoDispose` by default, keep-alive only for session, config, reference caches.
- One-shot effects (navigation, snackbars) are emitted through a listener on state, never inside `build`.

## Navigation
`go_router` with typed routes. Redirect chain: not authenticated → `/login`; authenticated but account gate (customer: preparing/pending/blocked) → gate screen; route-level `requires` permission check for staff. Deep links restore the intended target after login.

## Failures
Repositories throw `AppFailure` (sealed): `Network`, `Timeout`, `Unauthorized`, `Forbidden(permission?)`, `NotFound`, `Conflict(versionConflict|inProgress)`, `Validation(fieldErrors)`, `Business(code)`, `RateLimited(retryAfter)`, `Server`, `Unknown`, each carrying `correlationId`. `AsyncValue.error` carries them to the UI; **one** widget (`AsyncValueView`) renders loading/empty/error consistently with retry and the support code.

## Code generation
Allowed: OpenAPI client (P2.1), `freezed` + `json_serializable`, `go_router_builder`, `drift`. All generated files are reproducible in CI; hand edits are forbidden. Build runner runs only per package.

## Cross-cutting
Logging via `core` interface; time via injected `Clock`; ids via injected generator; config via typed `AppConfig`; feature flags from `GET /v1/config`. No singletons, no static mutable state.
