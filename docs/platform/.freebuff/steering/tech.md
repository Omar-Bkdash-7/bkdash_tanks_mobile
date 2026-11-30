# Tech
Flutter (pinned in P1.1), Dart pub workspace monorepo. Riverpod, go_router, Dio + generated OpenAPI client, Decimal money types, flutter_secure_storage, Drift cache, ARB l10n, mocktail/goldens/integration_test.
Never: `double` for money, hand-edited generated code, secrets in repo, new packages without an ADR, direct Dio use in UI.
Always: Idempotency-Key on state transitions, `version` on edits, redacted logs, support code (correlationId) on errors.
