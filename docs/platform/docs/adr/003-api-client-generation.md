# ADR 003 — Generated API client over Dio
**Status:** Accepted (2026-12-06)
## Context
The pinned contract (`contracts/openapi.json`, backend `28a350c`) has 151
operations over 26 tags and 151 named schemas. Hand-written models and methods
would drift. P2.1 compares generators against the real contract on: decimal
strings, nullability, enums with an unknown fallback, build time, diff size and
maintenance.
## Decision
Use **`swagger_parser 2.4.0`** with `http_client: dio`, `serializer: plain`,
`response_mode: first_success`, `unknown_*_values: preserve` and
`generate_docs: true`. `tool/gen_api.sh` runs `tool/gen_api.dart` against the
pinned `contracts/openapi.json` and writes
`packages/api_client/lib/src/generated`; generated code is committed and never
edited. `--check` regenerates and diffs, so CI fails on drift.

The generated stack is plain Dart DTOs (`fromJson`/`toJson`, explicit `toJson`
for nullable fields, unknown enum values preserved) plus one Dio client per
tag and a `BkdashApi` facade. It has no `build_runner` step and no runtime
dependency beyond Dio, which the hand-written client already used.

17 query parameters in the pinned contract still lack a `schema.type`. A
consulted overlay inside `tool/gen_api.dart` adds `type: string` with semantic
formats (`date-time`, `date`, `uuid`); the contract itself is unchanged. The
tool fails on an untyped parameter without an override, an unused override, or
an override the backend has since typed.

`tool/gen_api_fixtures.dart` extracts the 34 request, response and schema
examples, maps each to a generated DTO and writes typed fixtures to
`packages/testing`; `--check` is the P1.7 gate.
## Evidence
Measured on the real contract:

| Generator | Output after codegen | Generation | Other |
|---|---|---|---|
| `swagger_parser` plain + Dio | **522 files / 34,012 lines** | ~10–25 s | analyze clean; no `build_runner` |
| `swagger_parser` Retrofit + freezed | 1,351 files / 174,172 lines | 9.6 s + 82 s `build_runner` | 494 `.freezed.dart`, 336 `.g.dart`; new deps |
| `openapi-generator` `dart-dio` / built_value | 294 files / 58,567 lines | ~5 s | Java toolchain; `build_runner`; no native `--check`; untyped params became `JsonObject?` |

The plain mode was chosen because it satisfies every P2.1 requirement without
the 5× file growth and 82-second builder step. Value equality and `copyWith`
are not required by P2.1; they can be added to individual hand-written domain
models if a later task needs them.

Verified: `dart run tool/gen_api.dart --check` (151 operations, 522 files),
`dart run tool/gen_api_fixtures.dart --check` (34 examples), no `type: number`
in the contract, no `double`/`num` DTO fields, and every operation has a
generated method.
## Consequences
Contract quality (P0.1) is the quality ceiling. Regeneration is part of CI.
Backend contract changes that touch an overridden query parameter require a
matching overlay update; the tool reports it. Generated DTOs are data shapes,
not domain objects: no `copyWith`, equality or validation. The generator
version and options are pinned so a dependency bump cannot silently rewrite the
committed output.
## Alternatives considered
Hand-written client (drift risk); GraphQL (not the backend contract);
`swagger_parser` Retrofit + freezed (rejected: build time and diff size);
`openapi-generator` `dart-dio` (rejected: Java toolchain, no native check,
untyped-parameter ergonomics).
