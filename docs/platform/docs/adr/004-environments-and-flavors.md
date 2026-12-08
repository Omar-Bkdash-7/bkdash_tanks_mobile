# ADR 004 — Environments, flavors and the bootstrap configuration
**Status:** Accepted (P1.3)
## Context
Two apps, three deployments (`dev`, `staging`, `prod`). A build must know which
deployment it belongs to before the first screen, and the wrong pairing
(a `dev` build hitting production) must be impossible, not unlikely. The
per-deployment facts that change without a new binary (currency pair, factory
time zone, decimal places, order-state matrix) already come from
`GET /v1/config`.

## Decision

### What is compiled in
`config/{dev,staging,prod}.json` at the workspace root, read by both apps with
`--dart-define-from-file`. Two keys only:

| Key | Meaning |
|---|---|
| `APP_ENV` | `dev`, `staging` or `prod` |
| `API_BASE_URL` | the `/v1` origin, scheme and host required |

`AppConfig` (in `packages/core`) parses both and **throws** on a missing, empty
or non-http value, so a build that forgot the file fails in `main()` instead of
calling a default origin. Everything else — currency, time zone, decimals,
pagination, the order-state matrix — is read at runtime, never compiled in.

No secret can live in these files: a `--dart-define` value is readable in the
binary, and they are committed.

`dev` points at `http://10.0.2.2:8081` (the Android emulator's alias for the
host); pass `--dart-define=API_BASE_URL=http://localhost:8081`, or the host's LAN
address for a physical device. `8081` is the local compose gateway
(`GATEWAY_PORT` in `deploy/compose/.env`); the kind cluster keeps `8080`, so both
can run at once. `staging` and `prod`
use `https://api.{staging.,}bkdash.example` **placeholders** until the real
hosts exist — they are greppable on purpose.

### Android
One flavor dimension, `environment`, with `dev`, `staging` and `prod`:

| Flavor | applicationId | Launcher name | Icon |
|---|---|---|---|
| `dev` | `com.bkdash.tanks.customer.dev` / `com.bkdash.tanks.staff.dev` | BKDash Dev / BKDash Staff Dev | amber |
| `staging` | `…​.staging` | BKDash Staging / … Staging | violet |
| `prod` | `com.bkdash.tanks.customer` / `com.bkdash.tanks.staff` | BKDash / BKDash Staff | teal / blue |

The Kotlin package is `com.bkdash.tanks.{customer,staff}` and does not move; only the
application id is suffixed, which is what lets all three install side by side.
The launcher name comes from `@string/app_name`, overridden per flavor with
`resValue`; the icons live in `android/app/src/<flavor>/res/mipmap-*/`.

### iOS — out of scope
**Decision (2026-11-30):** the apps are **Android only**. Building and shipping
iOS needs a macOS host with Xcode, which this project does not have; an
unbuildable, untested iOS project in the repository is worse than none, because
it silently rots and every later change pays for it.

The generated `ios/` folders, the eighteen flavor build configurations, the
three shared schemes and the `CFBundleDisplayName` substitution were therefore
**removed**. If iOS is ever needed, `flutter create --platforms=ios` regenerates
the platform folder and the flavor wiring is a day of work repeating the Android
table below; nothing in `packages/` or `lib/` is Android-specific.

### App icon placeholders
The thirty Android PNGs are generated placeholders (a colour per flavor plus
three bars), committed so the three flavors are visually distinguishable on a
launcher today. Replacing them with the brand icon is a design task, not a code
task.

### Runtime configuration
`SystemConfigClient` (in `packages/api_client`, over Dio):
- caches the validated `SystemConfig` in memory for `maxAge` (12 h by default);
- sends the stored `ETag` as `If-None-Match` and reuses the body on `304`;
- shares one in-flight request between concurrent callers;
- throws `SystemConfigException` (never a bare `DioException`) carrying the
  cause, and never caches a body that does not match the contract.

The gateway does not send `ETag` yet, so today every revalidation returns a full
body; the client already handles the `304` path for when it does. The cache is
in-memory: a fresh launch revalidates. Persisting it is `data_cache`'s job (P3).

### Testing
`packages/core` is pure Dart, so it tests with `package:test`. The Flutter SDK
pins `test_api 0.7.12`, so `test` is pinned to **1.31.1** — the last release
whose `test_api` is that version. Bumping Flutter means bumping this pin.

## Consequences
- Every artefact is flavored: `flutter build apk --flavor dev …` is the only
  supported build; there is no unflavored output to accidentally ship.
- The three builds are installable together on one device, which is what makes
  "test dev before staging" practical.
- Bundle ids, names and the two defines are duplicated across the two apps and
  the three flavors: a rename touches both `build.gradle.kts` files, the icon
  folders and `config/*.json`. Accepted — it changes once.
- A build error is the only failure mode for a missing define, which is louder
  than a default pointing at production.

## Alternatives considered
- **Runtime environment switch** (a hidden screen): rejected — a tester can
  then point a store build at staging.
- **One bundle id, environment from the binary name**: rejected — the OS would
  treat them as one app.
- **Full `flutter_flavorizr` generation**: rejected — it rewrites the native
  projects wholesale and is hard to review; the checked-in result here is
  small and readable.
