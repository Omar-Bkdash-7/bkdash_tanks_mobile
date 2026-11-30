# 07 — Data, offline policy, performance

## Offline policy (ADR-005)
**Online-first.** Reads are cached; financial writes are never queued blindly offline in v1.
| Data | Strategy |
|---|---|
| Config (`/config`) | Cache with ETag; refresh on launch/resume |
| Reference (items, categories, units, accounts, price lists, customers list for staff, customer catalog) | Drift cache, stale-while-revalidate, TTL per type (default 10 min), invalidate on own mutation, per-user namespace, purge on logout |
| Documents (orders, invoices, statements…) | Network first; keep last page in memory/cache for instant reopen; never presented as final when stale (show “updated hh:mm”) |
| Drafts that cost effort (stocktake counts, attendance roll-call, long forms) | Saved locally as drafts per user; explicit “Submit” sends online |
| Money postings | Online only; request key persisted in the **pending-submission tray** until a definitive answer so a retry after timeout/kill reuses the same `Idempotency-Key` |

Connectivity: `connectivity_plus` only as a hint (real signal = request failure). Offline banner, actions needing network disabled with explanation. Pagination state survives rotation/process restore where cheap.

## Pagination and lists
Offset pagination, page size 50 (catalog 100), infinite scroll with footer loader; de-duplicate by id when pages overlap; refresh resets; stable sort keys. Use `ListView.builder`/slivers, `itemExtent`/prototype where rows are uniform; `const` constructors; keys for reorderable items; no `shrinkWrap` lists in scrollables.

## Performance budgets (initial; calibrated by the baseline measured in P1.2, then enforced)
| Metric | Budget | Measured by |
|---|---|---|
| Cold start to first interactive frame | ≤ 2.0 s on reference mid-range Android (3 GB RAM, Android 10+) | profile build + timeline |
| Warm open of a cached list | ≤ 300 ms to first rows | integration perf test |
| Janky frames (build or raster > 16 ms) on list scroll | < 1 % over a 1,000-row list | `integration_test` frame timings |
| JSON decode of ≥ 500 KB payloads | off the UI isolate (`compute`/`Isolate.run`) | code review + test |
| Release size per app (arm64 split) | ≤ 30 MB baseline, report each PR | CI size report |
| Memory on list screens | no growth across 5 full scrolls | DevTools check |
| Network | one in-flight request per screen refresh; coalesce duplicates; gzip | interceptor tests |

Rules: images only where the backend provides them (none today) with `cached_network_image`-style caching and fixed placeholders; avoid opacity/clip layers in lists; `RepaintBoundary` only after measuring; `select` on providers; no work in `build`; heavy mapping in repositories, not widgets; startup defers non-critical init (crash SDK after first frame, cache warm-up async).

## Measurement workflow
Profile mode on the reference device; `flutter run --profile --trace-startup`; DevTools Performance and Memory; `integration_test` with `traceAction` for scroll scenarios; results stored in `docs/perf/` and compared in PRs that touch list-heavy screens.
