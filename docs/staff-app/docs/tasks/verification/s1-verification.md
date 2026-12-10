# S1 — Dashboard and home: verification record

Date: 2026-12-09. Branch `feat/s0.4-document-ui-kit` (head `a662d6a` plus this
work), Flutter 3.47.9 / Dart 3.13.7, Windows. Task: [`s1.md`](../s1.md) S1.1 and
S1.2; design [`07`](../../design/07-finance-reports.md) and
[`02`](../../design/02-navigation-permissions.md).

## What was built

| Layer | File | Behaviour |
|---|---|---|
| Dashboard types | `apps/staff/lib/features/dashboard/domain/dashboard_snapshot.dart` | `GET /v1/dashboard` in the app's own types: five parts, each `DashboardAvailable<T>` or `DashboardUnavailable<T>` with the gateway's reason, plus `generatedAt`, `businessDate`, `baseCurrency` and `partial`. A part that is neither shape throws `FormatException` instead of rendering a wrong number. |
| Dashboard transport | `apps/staff/lib/features/dashboard/data/dashboard_repository.dart` | One `GET /v1/dashboard` through the session's Dio (auth header, correlation id, failure mapping). The body is parsed by the domain type rather than the generated union accessors, which would turn five cards into a type switch. |
| Dashboard state | `apps/staff/lib/features/dashboard/application/dashboard_controller.dart` | `DashboardController` serves a cached answer younger than 60 s and re-reads otherwise; `refresh()` always asks the server and keeps the previous figures until the new answer lands. `dashboardCurrencyProvider` holds the selected currency (null = base). |
| Dashboard UI | `apps/staff/lib/features/dashboard/presentation/dashboard_section.dart` | Five `BkdStatCard`s (receivables, payables, stock value, cash, today's sales), each with its own unavailable state and retry; `BkdSegmentedSwitch` for the currency, shown only when the gateway sent an `fxRate`; the “as of” stamp; skeleton on first load and the shared error card with retry. Amounts go through `Money` + `MoneyFormatter`; the secondary view divides by the official rate (base units per secondary unit). |
| Queue types and transport | `apps/staff/lib/features/home/domain/home_queue.dart`, `data/home_queue_repository.dart` | Three counts from the list endpoints with `limit=1`, reading the contract's `total`: orders `REQUESTED`, customers `PENDING_APPROVAL`, invoices `DRAFT`. |
| Queue state | `apps/staff/lib/features/home/application/home_queue_controller.dart` | One call per row; a failed row is null (hidden), not zero. Without `sales:read` the queue is empty and makes no calls. |
| Queue UI | `apps/staff/lib/features/home/presentation/action_queue_section.dart` | The three rows with a warning badge and a deep link into Sales carrying the status filter; “Nothing is waiting for you now.” only when all three counts read zero. |
| Quick actions | `apps/staff/lib/features/home/presentation/quick_actions_section.dart` | New invoice (`sales:write`), Record payment and Cash sale (`sales:pay`), Stock check (`inventory:read`), Attendance (`hr:write`); an action without its claim is absent, not disabled. |
| Home | `apps/staff/lib/features/home/presentation/home_screen.dart` | Dashboard, queue and quick actions above the existing environment card and module shortcuts; `RefreshIndicator` and a `WidgetsBindingObserver` resume both refresh the claims, the dashboard and the queue. |
| Strings | `packages/l10n/lib/l10n/app_ar.arb`, `app_en.arb` | 25 new `dashboard_*` and `home_*` keys in both languages; the generated localisations are committed and the “both locales load every string” test lists them. |

## Contract use

| Surface | Rule |
|---|---|
| `GET /v1/dashboard` | Five independent parts; `partial` is shown as each card's own state, never as a failed screen. |
| `fxRate` | The official rate the gateway used (base units per one secondary unit); the toggle divides by it and rounds once through `Money`. No rate → no toggle. |
| `GET /v1/orders`, `/v1/customers`, `/v1/invoices` | `limit=1` plus the status filter; the count is `total`, so the queue never downloads a page. |
| Permissions | `reports:read` for the dashboard, `sales:read` for the queue, one claim per quick action; the server stays authoritative. |

## Decisions recorded

- **The dashboard is five parts, not one screen state.** A failed part is a
  card with a retry; the screen has no “dashboard failed” state except when the
  whole request fails.
- **The cache is 60 s and only the cache.** Pull-to-refresh, a retry and a
  resume always go to the server; the cache only stops a second round of five
  service calls when the user leaves Home and returns.
- **The currency toggle needs a rate.** Without `fxRate` the switch is not
  shown, because a converted figure without a published rate would be invented.
- **A missing count is not a zero.** A failed queue row is hidden; “nothing is
  waiting” is only said when all three counts actually read zero.
- **Quick actions are absent without their claim.** A disabled button still
  teaches a job the user cannot do (design 02).
- **The queue reads totals, not rows.** `limit=1` keeps the home cheap on a
  large order book.

## Invariants proven by tests

- **Partial dashboard.** A body with `suppliers: { ok: false, reason:
  'unavailable' }` still renders Receivables, Stock value and the other cards;
  exactly one card says it is temporarily unavailable.
- **Retry is per section.** Tapping Retry on the failing card re-reads the
  dashboard and the card renders its number; the rest of the screen is not
  rebuilt from scratch.
- **Currency.** 1,250,000 SYP at 15,000 SYP/USD shows 83.33 after selecting
  USD; the base view shows 1,250,000.00.
- **Cache.** Two reads within 60 s make one call; `refresh()` makes a second;
  a clock moved 61 s forward makes the next read fetch again.
- **Parsing.** A part with `ok: true` and no `data` throws `FormatException`;
  totals, the rate and the aging buckets are read from the contract's fields.
- **Permissions.** Without `reports:read` the home explains the missing
  permission and shows no card; a reader sees no quick action; a clerk sees
  exactly New invoice, Record payment and Cash sale.
- **Queue.** The three counts render as 4 / 2 / 1, and a resume re-reads them
  (7 after the server changed). A queue whose three reads all fail shows the
  unavailable card and its retry re-reads them.

## Gates run

| Gate | Command | Result |
|---|---|---|
| format | `dart format --output=none --set-exit-if-changed apps/staff/lib apps/staff/test packages/l10n/lib packages/l10n/test` | clean after formatting the four new files |
| analyze | `dart analyze lib test` in `apps/staff` | `No issues found!` |
| app tests | `flutter test --concurrency=1` in `apps/staff` | **166 passed** (153 before S1 + 13 new) |
| l10n tests | `flutter test --concurrency=1` in `packages/l10n` | **50 passed** |
| boundaries | `dart run tool/check_boundaries.dart` | 11 workspace packages, table honoured |
| no binary floats | `dart run tool/check_no_double.dart` | passed |
| CI | — | not run from this host; nothing was pushed |

## Not verified here

- **No golden pixels.** The dashboard and the home are covered by widget
  tests; no golden sheet was added or recorded, because the Linux `goldens`
  workflow has not captured one for these screens.
- **No live gateway.** Every dashboard body, count and failure came from a mock
  adapter. The real `GET /v1/dashboard` composition, its per-service timeouts
  and the real `total` values were not exercised.
- **No device run.** The home was not opened on an emulator or a phone.
- **The quick actions have no destination screens yet.** They deep-link to
  `/sales`, `/inventory` and `/more/hr` with an `action` query, and those routes
  are still placeholders; no form reads the query.
- **Coverage was not re-measured.** The suite passes; the 80 % floor was not
  re-run for this change.
- **The host was short of resources.** The C: drive had no free space and the
  machine under 2 GB of RAM during the run, so the suite was run with
  `--concurrency=1` and the analyzer with a capped heap. That is an environment
  fact, not a code result.

## Run it

```bash
cd bkdash_frontend/apps/staff
dart analyze lib test
flutter test --concurrency=1

cd ../../packages/l10n
flutter test --concurrency=1

cd ../..
dart run tool/check_boundaries.dart
dart run tool/check_no_double.dart
```

## Review follow-up (2026-12-10)

- The customers queue row's `?status=PENDING_APPROVAL` is now consumed by the
  S2.1 customers list; the orders and drafts rows still carry their status for
  S2.4/S2.5. A non-customer status (or an unknown one) is ignored, not parsed
  as a customer status.
- A failed queue section is still hidden, but the failure is logged with its
  error and stack trace; a queue where all three failed says so once and offers
  a retry instead of showing only its title.
- The dashboard skeleton now mirrors all five cards (two columns on a tablet),
  and the queue skeleton reserves three rows, so the home does not jump when the
  data arrives. The home's environment/origin test scrolls to that card now,
  because the five-card placeholder pushes it past the first viewport on a
  phone-sized surface.
