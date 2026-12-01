# Pinned backend contract

This directory is a **pinned copy** of the backend's generated `/v1` contract.
The backend repository remains the source of truth; this copy exists so a
frontend checkout and its CI do not need `../bkdash_backend`.

| File | Source in `bkdash_backend` | Purpose |
|---|---|---|
| `openapi.json` | `docs/openapi/openapi.json` | The generated OpenAPI document P2.1 generates the Dart client from. |
| `error-codes.json` | `docs/openapi/error-codes.json` | `code` → HTTP status, English text and Arabic text. |
| `permissions.json` | `libs/common/src/permissions.ts` | The permission catalogue, grouped by module, plus the flat list. |
| `contract.lock.json` | generated here | Backend commit, contract version, counts and SHA-256 of each file. |

## Updating it

In the backend repository:

1. Make the backend change and run `npm run openapi:generate` and
   `npm run errors:generate`.
2. Bump `contractVersion` if the change is not purely additive (semver: breaking
   = major, additive = minor, documentation = patch). Tag the backend release
   `contract-vX.Y.Z`.
3. Merge the backend pull request.

In this repository:

```bash
dart run tool/sync_contract.dart ../bkdash_backend
dart run tool/gen_error_codes.dart
```

Then regenerate the API client (P2.1) and commit the bundle, the generated
catalogue, the generated client and the lock together.

Do **not** hand-edit any file in this directory. `tool/check_contract.dart`
verifies the hashes, counts, operation metadata, `$ref` resolution, error
catalogue and the permission snapshot used by `packages/core`.

## CI

`.github/workflows/ci.yml` runs:

```bash
dart run tool/check_contract.dart
dart run tool/gen_error_codes.dart --check
```

The first fails if the bundle was edited without re-syncing. The second fails if
the generated Dart error catalogue is stale. Neither needs the backend checkout.
