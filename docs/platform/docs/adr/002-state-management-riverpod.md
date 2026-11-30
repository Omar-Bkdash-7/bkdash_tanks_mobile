# ADR 002 — State management and DI: Riverpod
**Status:** Accepted (P1.1)
## Context
Solo/AI-assisted development needs compile-safe DI, small boilerplate and easy overrides in tests.
## Decision
Riverpod (`Notifier`/`AsyncNotifier`), no Riverpod codegen; `go_router` for navigation; `freezed`/`json_serializable` only where immutability/unions pay off.

Versions pinned in P1.1 from pub.dev on 2026-11-30: `flutter_riverpod 3.5.0`
(SDK ^3.12.0), `riverpod_lint 3.2.0` + `custom_lint 0.8.1` (lint plugin, added
with the first provider in P2.2), `go_router 18.1.4` (SDK ^3.12.0),
`freezed 4.0.3`, `freezed_annotation 3.1.0`, `json_serializable 6.15.2`,
`build_runner 2.17.1`. All of them resolve on the pinned Dart 3.14.0.

No Riverpod codegen keeps `build_runner` out of the state layer; it runs only
where `freezed`/`json_serializable`/`drift` need it (P2.x).
## Consequences
Provider-based DI; conventions in `02-architecture.md`.
## Alternatives considered
BLoC, Provider, GetX.
