# S6 — Production verification

**Date:** 2026-12-14
**Branch:** `feat/s6`

## What landed

| Area | Files | Notes |
| --- | --- | --- |
| Equipment (S6.1) | `apps/staff/lib/features/production/{domain/equipment,data/equipment_repository,application/equipment_controller,presentation/*}` | List, detail, create and edit on the shared `PagedController`/`BkdPagedList`; type and retired chips send the gateway's query names; a create never sends `status`. |
| Recipes (S6.2) | `domain/bom.dart`, `data/boms_repository.dart`, `application/boms_controller.dart`, `presentation/bom*` | Draft edit, activate after one question, read-only view otherwise; an update never sends `itemId`; a component without waste omits the field. |
| Runs (S6.3) | `domain/production_run.dart`, `data/production_runs_repository.dart`, `application/runs_controller.dart`, `application/run_transitions.dart`, `presentation/run*` | One output per run (a second output is a second run), the contract's transition set, the counted actuals stored before the completion, the tray entry `production-complete:<runId>` and its status check and replay. |
| Fuel (S6.4) | `domain/fuel_log.dart`, `data/fuel_repository.dart`, `application/fuel_controller.dart`, `presentation/fuel*` | Record, list, detail and void with a typed reason; one `Idempotency-Key` per intent. |
| Reports (S6.5) | `domain/production_report.dart`, `data/reports_repository.dart`, `application/reports_controller.dart`, `presentation/reports_screen.dart` | Waste/output/fuel over a shared period, grouped bars, totals, rows and a CSV share. The body is fetched as text and parsed in `Isolate.run`. |
| Routing | `app/routes.dart`, `app/router.dart`, `app/app.dart` | `/production/runs`, `/production/fuel`, `/production/reports` added to the shell, the signed-in set, the intended set and the deep-link prefixes; the app root watches the run tray handlers. |
| Copy | `packages/l10n/lib/l10n/app_{en,ar}.arb` + generated files | 140 new keys in both languages. |
| Dependencies | `apps/staff/pubspec.yaml`, `pubspec.lock` | `fl_chart ^1.3.2`, `share_plus ^13.3.1`. |

## Decisions

- **Query names** come from the gateway's Zod schemas because the pinned OpenAPI omits the `@Query` definitions: `search,type,status,includeRetired,limit,offset`; `itemId,status,limit,offset`; `status,inventoryStatus,equipmentId,from,to,limit,offset`; `equipmentId,status,inventoryStatus,from,to,limit,offset`; reports `from,to,equipmentId,itemId`.
- **Cancel and reverse** send `{reason}`; the pinned OpenAPI omits the body, the gateway accepts an optional one. The same choice as S5.2/S5.3.
- **One output per run** keeps the completion sheet honest: one recipe, one counted quantity per line. The contract allows more; the UI does not pretend to.
- **Completion is two writes**: `PATCH` the counted actuals with the version, then `POST /complete` with the returned version and its own key. A timeout on either leaves the tray record the operator can check or replay.
- **A recipe-less output cannot send its counted quantities**: the gateway's `runOutputInputSchema` requires `bomId` to be a uuid and rejects an explicit `null`, and the update replaces the outputs list. So when a run has an output without a recipe, the actuals body omits the whole `outputs` array and only the counted materials travel. The count stays on the sheet for the operator but does not reach the server.
- **The tray registry** is chained, not replaced: the run provider keeps the purchase pair and dispatches by its id prefix, so sales, purchase and production each keep a check and a retry.
- **Reports parse off the main isolate** with `Isolate.run` over the raw body; the models are plain objects, so the result crosses the boundary unchanged.

## Checks run

| Check | Result |
| --- | --- |
| `dart format` on the changed directories | clean |
| `flutter analyze --fatal-infos` (whole workspace) | no issues |
| `flutter test test/features/production` | 54 passed |
| `flutter test` (staff app) | 587 passed |
| `flutter test` (`packages/l10n`) | 50 passed |
| `dart run tool/ci_check.dart` | passed, 5 workflows |

## Not verified here

- The S6.2 activation conflict was not confirmed on staging; the local test covers the confirm and the key only.
- The S6.3 kill-during-complete recovery and the stock effects were not exercised against a server or a device. The tray replay is covered by the same pattern S2.6/S5.2 use and by the local fakes.
- The S6.4 void idempotency was not replayed against a server.
- No goldens, no permission matrix on staging, no screen reader pass over the chart labels, and no smoothness measurement for a large report range.
- There is no device or emulator on this machine, so no production screen was looked at.
