# ADR 002 — State management and DI: Riverpod
**Status:** Accepted (P1.1)
## Context
Solo/AI-assisted development needs compile-safe DI, small boilerplate and easy overrides in tests.
## Decision
Riverpod (`Notifier`/`AsyncNotifier`), no Riverpod codegen; `go_router` for navigation; `freezed`/`json_serializable` only where immutability/unions pay off.

Versions pinned in P1.1 from pub.dev on 2026-11-30: `flutter_riverpod 3.5.0`
(SDK ^3.12.0), `riverpod_lint 3.2.0` (lint plugin, added with the first provider
in P2.4), `go_router 18.1.4` (SDK ^3.12.0), `freezed 4.0.3`,
`freezed_annotation 3.1.0`, `json_serializable 6.15.2`, `build_runner 2.17.1`.
All of them resolve on the pinned Dart 3.13.7.

The lint setup was corrected in P2.4. The ADR originally paired
`riverpod_lint 3.2.0` with `custom_lint 0.8.1`, but `custom_lint 0.8.1` requires
`analyzer ^8.0.0` while the workspace resolves analyzer 13.3.0. `riverpod_lint
3.2.0` now ships as an `analysis_server_plugin`, so it is declared once in the
root `analysis_options.yaml`:

```yaml
plugins:
  riverpod_lint: 3.2.0
```

`flutter analyze` / `dart analyze` then enforce it; no `custom_lint` runner and
no separate `dart run custom_lint` step. The plugin is pinned in the root
`pubspec.yaml` so every package of the workspace sees the same version.

No Riverpod codegen keeps `build_runner` out of the state layer; it runs only
where `freezed`/`json_serializable`/`drift` need it (P2.x).
## Consequences
Provider-based DI; conventions in `02-architecture.md`.
## Alternatives considered
BLoC, Provider, GetX.
