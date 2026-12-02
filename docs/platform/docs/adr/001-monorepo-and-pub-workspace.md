# ADR 001 — Monorepo with pub workspace, two apps
**Status:** Accepted (P1.1)
## Context
Two audiences (customers, staff) share auth, HTTP, money, l10n and design system.
## Decision
One repository, Dart pub workspace: `apps/customer`, `apps/staff`, `packages/*`. Melos only if scripting needs it.

- Root `pubspec.yaml` is `bkdash_workspace` (not an app); every member declares
  `resolution: workspace` and one `pubspec.lock` sits at the root.
- Folder names stay short (`packages/core`), package names are prefixed
  (`bkdash_core`) so an import never collides with a pub.dev package and the
  origin is visible at the call site. Apps: `apps/customer` → `bkdash_customer`,
  `apps/staff` → `bkdash_staff`.
- The dependency table of `02-architecture.md` is executable:
  `tool/check_boundaries.dart` reads `dart pub deps --json` and fails on a
  forbidden edge. It also fails when a workspace member has no rule, so a new
  package cannot be added silently.
- `tool/git-hooks/pre-commit` runs format, analyze and the boundary check;
  install per clone with `git config core.hooksPath tool/git-hooks`.

### Pinned toolchain
| What | Version | How it is pinned |
|---|---|---|
| Flutter | **3.47.9** (stable, 2026-10-29) | `.fvmrc`; CI installs the same version in P1.2 |
| Dart | **3.13.7** (bundled with Flutter 3.47.9) | `environment: sdk: ^3.13.0` in every pubspec |
| Lints | `flutter_lints 6.0.0` | root `dev_dependencies` + one root `analysis_options.yaml` |

The pin is the SDK installed on the development machine; nothing is downloaded
by the workspace. `.fvmrc` is only a recorded version — using FVM is optional,
and `flutter` from the PATH is fine when it is the pinned one.

**Why not 3.50.1 (Dart 3.14.0), the current stable since 2026-11-20:** that SDK
is not installed, and fetching it (FVM clone or the 1.1 GB official zip) ran at
~90 KB/s on this machine, i.e. hours. 3.47.9 is the newest patch of the previous
stable, it is supported, and every package version below resolves on Dart
3.13.7 (the highest floor is `freezed 4.0.3` / `riverpod_lint 3.2.0` at
`>=3.13.0`). Upgrading later is one change — `.fvmrc` plus `sdk: ^3.14.0` — and
belongs in its own task, never inside a feature branch.

### Package choices verified on pub.dev (2026-11-30)
None of these is added by P1.1 except the lints; the tasks that need them add them.

| Need | Package | Version | SDK floor |
|---|---|---|---|
| State/DI | `flutter_riverpod` | 3.5.0 | ^3.12.0 |
| Lint plugin | `riverpod_lint` / `custom_lint` | 3.2.0 / 0.8.1 | ≥3.13.0 |
| Navigation | `go_router` | 18.1.4 | ^3.12.0 |
| HTTP | `dio` | 5.11.1 | ≥2.18.0 |
| Models | `freezed` / `freezed_annotation` | 4.0.3 / 3.1.0 | ≥3.13.0 |
| JSON | `json_annotation` / `json_serializable` | 4.12.0 / 6.15.2 | ^3.9.0 / ^3.12.0 |
| Codegen | `build_runner` | 2.16.1 | ^3.11.0 |
| Database | `drift` / `drift_flutter` / `drift_dev` | 2.35.4 / 0.3.1 / 2.35.3 | ≥3.10.0 |
| Secure storage | `flutter_secure_storage` | 11.2.0 | ≥3.8.0 |
| Decimal | `decimal` | 3.2.7 | ≥3.3.0 |
| Formatting | `intl` | 0.20.3 | ^3.9.0 |
| Test doubles | `mocktail` | 1.0.5 | ≥2.12.0 |

`build_runner` is the one pin that moved: 2.17.1 needs `analyzer ^14.3.0`, and
the `test 1.31.1` this workspace keeps (the version `flutter_test` pairs with,
see P1.7) caps `analyzer` below 14. P2.6 resolved to 2.16.1, which generates the
same drift code; the pin moves when `test` does, in its own change.

`golden_toolkit` is **discontinued** on pub.dev — P1.7 uses the `flutter_test`
golden matchers plus a small helper of our own instead.

## Consequences
One copy of risky code; atomic cross-package changes; CI path filtering needed; apps never depend on each other.
## Alternatives considered
Single app with role switch; two repositories with private packages (kept as a fallback).
