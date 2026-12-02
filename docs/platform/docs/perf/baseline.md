# Performance baseline

The numbers every later change is compared against. Re-measure with the same
commands and the same Flutter version (3.47.9) on the same machine; a change of
either invalidates the comparison.

## Size (measured 2026-11-30)

| Artefact | Flavor | Bytes | MiB |
|---|---|---:|---:|
| `apps/customer/…/app-dev-release.apk` (arm64) | dev | 15 319 364 | **14.6** |
| `apps/staff/…/app-dev-release.apk` (arm64) | dev | 15 319 360 | **14.6** |
| `apps/customer/…/app-dev-debug.apk` | dev | 150 426 026 | 143.5 |
| `apps/staff/…/app-dev-debug.apk` | dev | 150 425 970 | 143.5 |

Commands:

```bash
cd apps/customer && flutter build apk --release --flavor dev \
  --target-platform android-arm64 --dart-define-from-file=../../config/dev.json
bash tool/size_report.sh size-report.md   # the same table CI publishes
```

Reading of the numbers: 14.6 MiB is Flutter's engine plus the empty app — there
is no feature code yet, so this is the floor, not a target. The debug APK is
~10× larger because it carries the debug engine for every ABI. CI publishes the
debug sizes on every pull request (step `Size report`), and the release number
moves only with a deliberate measurement like this one.

A per-file breakdown for a single build:

```bash
flutter build apk --release --analyze-size --target-platform android-arm64 \
  --flavor dev --dart-define-from-file=../../config/dev.json
```

## Startup (not measured yet)

No Android device or emulator is attached to the development machine, so the
cold-start baseline is **pending**. On the reference device:

```bash
flutter run --profile --trace-startup -d <device>
# then compare: adb shell am start -W -n com.bkdash.customer.dev/.MainActivity
```

Budget from `design/07`: first frame under 2 s on the reference device
(cold start, mid-range Android). This line stays "pending" until a device
exists; CI cannot measure it either (runners have no GPU device).

## Coverage baseline (2026-12-02)

Line coverage, enforced in CI with the floors of `design/08`:

| Package | Lines | Hit | % | Floor |
|---|---:|---:|---:|---:|
| `packages/core` | 263 | 263 | 100.0 | 95 |
| `packages/money` | 167 | 166 | 99.4 | 95 |
| `packages/l10n` | 252 | 235 | 93.3 | 85 |
| `packages/testing` | 87 | 87 | 100.0 | 85 |
| `packages/design_system` | 986 | 972 | 98.6 | 85 |
| `packages/data_cache` | 112 | 101 | 90.2 | 85 |
| `packages/api_client` | 108 | 108 | 100.0 | 85 |
| `apps/customer` | 20 | 20 | 100.0 | 80 |
| `apps/staff` | 20 | 20 | 100.0 | 80 |

The floors are deliberately below the current numbers: they catch a drop, not a
style. They rise with P2.1 (the generated client) and with each feature task that
adds screens.
