# Customer app — C5.2 performance pass

Date: 2026-12-13. Branch `feat/c5-hardening-release`, Flutter 3.47.9 /
Dart 3.13.7, Windows. Task: `docs/customer-app/docs/tasks/c5.md` C5.2. Budgets:
`docs/platform/docs/design/07-data-offline-performance.md`. Baselines and the
coverage floors: `docs/platform/docs/perf/baseline.md`.

**No Android device or emulator is attached to this machine.** The size and the
list-scaling properties below were measured here; the frame timings, the cold
start and the memory walk need the reference device and stay pending.

## Budgets

| Metric (design/07) | Budget | Measured today | Status |
|---|---|---|---|
| Cold start to first interactive frame | ≤ 2.0 s, mid-range Android | not measured | pending: needs a device |
| Warm open of a cached list | ≤ 300 ms to first rows | not measured | pending: needs a device |
| Janky frames on a 1,000-row scroll | < 1 % (build or raster > 16 ms) | frame timings pending; the list is lazy and paged | partly |
| JSON of ≥ 500 KB off the UI isolate | `compute` | statement yes; catalogue pages are 100 rows | pass by design |
| Release size, arm64 split | ≤ 30 MB | **25.1 MiB** (26 305 529 bytes) | **pass** |
| Memory on list screens across 5 scrolls | no growth | not measured | pending: needs DevTools |
| One in-flight request per refresh | yes | asserted in the tests below | pass |

## Size report

```
cd apps/customer && flutter build apk --release --flavor dev \
  --target-platform android-arm64 --dart-define-from-file=../../config/dev.json
bash tool/size_report.sh size-report.md
```

| Artefact | Bytes | MiB |
|---|---:|---:|
| `apps/customer/…/app-dev-release.apk` (arm64) | 26 305 529 | **25.1** |

The empty app measured 14.6 MiB on 2026-11-30 (`baseline.md`). Every customer
feature of C1–C4 — auth, catalogue, cart, checkout, orders, statement, account —
adds **10.5 MiB**, and 4.9 MiB of the 30 MiB budget is left. The build also
reports the Material icon font tree-shaken from 1 645 184 to 10 200 bytes.

A per-file breakdown of the same artefact:

```
flutter build apk --release --analyze-size --target-platform android-arm64 \
  --flavor dev --dart-define-from-file=../../config/dev.json
```

## The 1,000-row catalogue

`apps/customer/test/features/performance/catalogue_scale_test.dart`, two tests,
both green:

1. **Only the window is built.** With a total of 1,000 rows served 100 at a
   time, the first frame builds fewer than 30 `CatalogueItemTile`s, and the same
   holds after every fling: the count stays under 40 while the whole list is
   walked. A list that stopped being lazy would build all 1,000 and fail here.
2. **One request per page, none twice.** The offsets the app asked for are
   exactly `0, 100, …, 900`, once each, and a further fling at the end asks for
   nothing. The footer says "No more items" and no request follows — the scroll
   notification does not fire the last page again.

The paging itself is the catalogue controller's: 100 rows per page
(`CatalogueController.pageSize`, design/07), a duplicate row merged by id, and a
search or currency change that cancels its predecessor.

## The orders list

The orders screen draws through the same `BkdPagedList` as the catalogue, with
the same lazy `ListView.separated` and the same footer. It has no separate
1,000-row test: the widget under test is the same one, and inventing a thousand
orders in a fake would test the fixture, not the list. `flutter test
test/features/orders` — 44/44.

## Hotspots found and fixed

| Screen | Finding | Fix |
|---|---|---|
| Orders | `build` scheduled a `addPostFrameCallback` on every rebuild to re-arm the 30 s auto-refresh. A rebuild that changed nothing still queued work, and the callback ran after every frame of a scroll. | A `ref.listen` on the controller starts the timer when a non-terminal order arrives; it runs once per state change, not once per frame. |
| Cart | The same pattern: `build` queued a post-frame revalidation whenever the shown currency differed from the checked one, so every rebuild of the screen scheduled a callback. | A `ref.listen` on the effective currency revalidates once per switch. |

Reviewed and left alone, with the reason:

- The catalogue row watches two providers (the money scale and the formatter).
  A provider read is a map lookup and the values do not change per row, so the
  guard is not worth a `select`.
- `BkdCard` clips its corner with a `ClipRRect` and a `Material` per card. That
  is a cost per visible row, not per row in the list; the design system owns the
  shape and the staff app shares it. Change only against a measured frame
  timeline on the reference device.
- The only `shrinkWrap: true` list is inside a bottom sheet whose content is a
  few lines, not inside a scrollable, so the rule of design/07 holds.

## What to run on the reference device

```bash
# Cold start: the timeline of the launch, then the platform's own number.
flutter run --profile --trace-startup -d <device>
adb shell am start -W -n com.bkdash.customer.dev/.MainActivity

# Scroll timings, once an integration test drives the list.
flutter drive --profile -d <device> \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/perf_test.dart

# Memory: five full scrolls, DevTools Memory tab, compare the first and last.
```

The results belong in this file, under the table above, with the device name and
the Flutter version — a number without them cannot be compared later.

## Not verified here

- No cold-start, warm-open, frame-time or memory measurement: no device is
  attached and a CI runner has no GPU device.
- The size number is the `dev` flavor; `staging` and `prod` differ only in their
  configuration file and were not built.
- The 25.1 MiB is an APK, not an AAB. A store bundle removes the signing and
  compression differences, so its number will differ; the budget is written
  against the APK in design/07.
