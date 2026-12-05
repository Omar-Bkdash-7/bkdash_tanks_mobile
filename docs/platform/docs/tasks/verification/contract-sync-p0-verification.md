# Contract sync after P0 — verification log

Date: 2026-12-04. Host: Windows Dart/Flutter 3.13.7 via `cmd.exe` from WSL.

## Source

Backend `main` @ `ea7044f` (`feat(p0): complete the mobile-readiness gates`,
PR #47). The frontend pinned bundle was regenerated from that commit; no
contract file was edited by hand.

## What changed

| Artefact | Before | After |
|---|---|---|
| `contracts/openapi.json` | 144 operations, 110 paths, 1 named schema | **151 operations, 114 paths, 153 named schemas** |
| `contracts/error-codes.json` | 95 codes | **150 codes** |
| `contracts/permissions.json` | 26 permissions | 26 permissions (catalogue text only) |
| `packages/l10n/lib/src/backend_error_codes.g.dart` | 95 codes | **150 codes** |
| `docs/platform/docs/design/03-api-contract.md` | stale 144/95 snapshot | 151/153/150 snapshot; codegen-gap note removed |
| `packages/l10n/test/*` | asserted 95 codes | asserts 150 codes |

The contract now names every request body and success response, so P2.1 no
longer generates anonymous per-endpoint classes.

## Gates

| Gate | Command | Result |
|---|---|---|
| sync | `dart run tool/sync_contract.dart ../bkdash_backend` | `pinned contract 1.0.0 from ea7044f: 151 operations, 150 error codes, 26 permissions` |
| bundle integrity | `dart run tool/check_contract.dart` | `contract check OK: 151 operations, 150 error codes, 26 permissions, contract 1.0.0` |
| generated catalogue | `dart run tool/gen_error_codes.dart --check` | `error catalogue check OK: 150 codes, contract 1.0.0` |
| format | `dart format --set-exit-if-changed <changed dart files>` | 0 changed |
| analyze | `flutter analyze --fatal-infos` | `No issues found! (ran in 75.9s)` |
| boundaries | `dart run tool/check_boundaries.dart` | `passed: 11 workspace packages, table honored` |
| CI configuration | `dart run tool/ci_check.dart` | `passed: 3 workflows` |
| l10n tests | `flutter test` in `packages/l10n` | **52 passed** |
| core tests | `flutter test` in `packages/core` | **70 passed** |

## Not checked

- The full workspace `flutter test` was not run on this host; CI runs it. Only
  the two packages touched by the catalogue/fixture were run locally.
- P2.3's exhaustive catalogue test lives on `feat/p2.3-error-presentation`; it
  must be rebased on this bundle and re-run before #24 merges.
- The backend contract still carries a localhost `servers` entry and two unused
  health components (P0.1 follow-up); this sync does not hide those warnings.
