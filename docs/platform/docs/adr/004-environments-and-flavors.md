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

`dev` points at `http://10.0.2.2:3000` (the Android emulator's alias for the
host); pass `--dart-define=API_BASE_URL=http://localhost:3000` for the iOS
simulator or the host's LAN address for a physical device. `staging` and `prod`
use `https://api.{staging.,}bkdash.example` **placeholders** until the real
hosts exist — they are greppable on purpose.

### Android
One flavor dimension, `environment`, with `dev`, `staging` and `prod`:

| Flavor | applicationId | Launcher name | Icon |
|---|---|---|---|
| `dev` | `com.bkdash.customer.dev` / `com.bkdash.staff.dev` | BKDash Dev / BKDash Staff Dev | amber |
| `staging` | `…​.staging` | BKDash Staging / … Staging | violet |
| `prod` | `com.bkdash.customer` / `com.bkdash.staff` | BKDash / BKDash Staff | teal / blue |

The Kotlin package is `com.bkdash.{customer,staff}` and does not move; only the
application id is suffixed, which is what lets all three install side by side.
The launcher name comes from `@string/app_name`, overridden per flavor with
`resValue`; the icons live in `android/app/src/<flavor>/res/mipmap-*/`.

### iOS
The same three names as **shared schemes** (`dev`, `staging`, `prod`) and, per
scheme, the build configurations `Debug-<flavor>`, `Profile-<flavor>` and
`Release-<flavor>` that `flutter build ios --flavor <flavor>` looks for. Each
Runner configuration carries its own `PRODUCT_BUNDLE_IDENTIFIER`
(`com.bkdash.customer[.dev|.staging]`) and `APP_DISPLAY_NAME`, which
`Info.plist` reads through `CFBundleDisplayName`.

The template's base configurations (`Debug`, `Release`, `Profile`) keep the
**production** identity. Only the flavor schemes are supported — CI never builds
the `Runner` scheme. iOS icons are not per flavor yet: they need real artwork
and a macOS lane to produce them, so they stay on the template icon (recorded as
an open item).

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
- Bundle ids, names and the two defines are duplicated across Android/iOS and
  the two apps: a rename touches `build.gradle.kts`, `project.pbxproj`, the
  schemes and `config/*.json`. Accepted — it changes once.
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
