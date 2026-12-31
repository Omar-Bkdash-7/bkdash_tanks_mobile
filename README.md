# Bkdash Mobile

![Flutter](https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-3.5-0553B1?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-API%2024--36-3DDC84?logo=android&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Crashlytics%20%2B%20FCM-FFCA28?logo=firebase&logoColor=black)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI%2FCD-2088FF?logo=githubactions&logoColor=white)

Flutter workspace for the Bkdash factory ERP: two Android applications and the
shared Dart packages they use. The apps talk to the sibling backend
(`../bkdash_backend`) through its pinned OpenAPI contract.

## Contents

- [Applications](#applications)
- [Shared packages](#shared-packages)
- [Technology stack](#technology-stack)
- [Project structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Install and run](#install-and-run)
- [Build and containers](#build-and-containers)
- [Release versions](#release-versions)
- [Contract workflow](#contract-workflow)
- [Security](#security)
- [Availability](#availability)
- [Checks and CI/CD](#checks-and-cicd)
- [Troubleshooting](#troubleshooting)

## Applications

| App | Package | Description | Audience |
|---|---|---|---|
| Customer | `apps/customer` (`bkdash_customer`) | OTP login, own-priced catalog, orders, statement, account deletion, notifications, settings | Wholesale customers |
| Staff | `apps/staff` (`bkdash_staff`) | Permission-driven dashboard, sales, payments, inventory, procurement, production, HR/payroll, finance, user admin, app lock | Owner, managers and staff |

Both apps use:

- Passwordless email OTP login with token refresh and revocation handling.
- Arabic (RTL, default) and English, light and dark themes, text scaling.
- Exact decimal money as strings; no floating-point money.
- Offline hints and cached catalog data with Drift.
- Optional Firebase Crashlytics crash reporting and FCM push notifications.
- Runtime update gate driven by `minAppVersion` from `GET /v1/config`.

Android application IDs:

| Flavor | Customer | Staff |
|---|---|---|
| dev | `com.bkdash.tanks.customer.dev` | `com.bkdash.tanks.staff.dev` |
| staging | `com.bkdash.tanks.customer.staging` | `com.bkdash.tanks.staff.staging` |
| prod | `com.bkdash.tanks.customer` | `com.bkdash.tanks.staff` |

## Shared packages

| Package | Purpose |
|---|---|
| `packages/core` | Shared app core and environment wiring |
| `packages/api_client` | Generated API client and HTTP stack (Dio), errors and retries |
| `packages/auth` | OTP session state machine, token storage and refresh, secure cache |
| `packages/money` | Decimal-safe money and quantity types |
| `packages/design_system` | Theme, components, accessibility and golden tests |
| `packages/l10n` | Arabic and English localisation |
| `packages/data_cache` | Drift database for offline catalog cache |
| `packages/observability` | Structured diagnostics, PII-free logs, crash reporting seam |
| `packages/testing` | Shared test fixtures and harnesses |

## Technology stack

| Area | Technology |
|---|---|
| Workspace | Dart pub workspace with `apps/` and `packages/` |
| Framework | Flutter 3.47.9, Dart 3.13 |
| State and routing | `flutter_riverpod` 3.5.0, `go_router` 18.2.1 |
| HTTP | Dio 5.11.1 with generated API client |
| Local data | Drift (`bkdash_data_cache`), `shared_preferences` |
| Security | `local_auth` 3.0.4, Flutter secure storage, encrypted cache box |
| Backend services | Firebase Core 5.3.0, Firebase Messaging 17.2.0, Crashlytics |
| UI and utilities | `fl_chart`, `bkdash_design_system`, `image_picker`, `connectivity_plus`, `share_plus`, `url_launcher`, `country_picker` |
| Money | `decimal` 3.2.7 and internal string-only money rules |
| Code generation | `swagger_parser` 2.5.0, Riverpod lints 3.2.0 |
| Build tools | Gradle, Kotlin, Android SDK 36, Java 17 |
| CI/CD | GitHub Actions |

## Project structure

```text
bkdash_frontend/
├── apps/
│   ├── customer/             # wholesale customer app
│   └── staff/                # permission-driven staff app
├── packages/                 # shared Dart workspace packages
├── contracts/                # pinned backend OpenAPI, errors, permissions
├── config/                   # dev, dev-device, staging, prod JSON configs
├── tool/                     # run, sync, generate and check scripts
├── docs/
│   ├── platform/             # shared foundation plan and release checklist
│   ├── customer-app/         # customer app design and tasks
│   └── staff-app/            # staff app design and tasks
└── .github/workflows/        # CI, release, nightly e2e, dependencies, secrets
```

## Prerequisites

- Flutter 3.47.9 and Dart 3.13 (`.fvmrc` pins Flutter 3.47.9)
- Android Studio with Android SDK 36, build-tools 36, platform-tools
- JDK 17
- A physical Android device or an emulator
- The backend gateway running locally on port 8081 for dev builds

On Windows, run Flutter natively, not from WSL on `/mnt/c`: the SDK shell scripts
have CRLF line endings and fail under WSL.

## Install and run

```bash
flutter pub get
```

### Quick start scripts

The scripts use built-in Windows PowerShell, so `pwsh` is not required:

```powershell
tool\run_dev.cmd -App customer -Target usb
tool\run_dev.cmd -App staff -Target emulator
```

- **USB phone:** with an authorized ADB device, `run_dev.cmd` automatically
  runs `adb reverse tcp:8081 tcp:8081` and uses `http://127.0.0.1:8081`. This
  bypasses Wi-Fi isolation and Windows Firewall, so changing IP addresses do
  not break the app.
- **LAN / Wi-Fi only:** pass `-Transport lan` (or disconnect ADB). The script
  reads `config/dev-custom.json` when present, otherwise it derives the host
  LAN address. The phone and host must share the network and the firewall must
  allow the port. `-ApiBaseUrl http://<ip>:8081` overrides the origin directly.
- **Emulator:** uses `10.0.2.2` to reach the host.
- The script checks `GET /v1/config` before launching. Pass `-SkipBackendCheck`
  to skip that check.

From an app folder:

```powershell
cd apps\customer
.\run.cmd
```

### Direct Flutter commands

A bare `flutter run` is not supported. Gradle rejects it because every variant
belongs to a flavor:

```bash
cd apps/customer
flutter run --flavor dev --dart-define-from-file=../../config/dev.json          # emulator
flutter run --flavor dev --dart-define-from-file=../../config/dev-device.json   # USB after adb reverse
```

IDE run configurations in `apps/*/.vscode` and `apps/*/.idea` pass the flavor
and config file automatically. In VS Code, open `bkdash.code-workspace` from the
parent folder or the frontend folder and choose a **dev, USB phone** config.

If a dev build cannot read the server configuration, the startup error screen
offers a **Server address** field. The override is stored on the device and is
ignored by staging and production builds.

### Configuration files

| File | Environment | API base URL |
|---|---|---|
| `config/dev.json` | dev, emulator | `http://10.0.2.2:8081` |
| `config/dev-device.json` | dev, USB reverse tunnel | `http://127.0.0.1:8081` |
| `config/dev-custom.json` (optional, ignored by git) | dev, LAN/custom phone | your host IP, e.g. `http://192.168.1.114:8081` |
| `config/staging.json` | staging | `https://api.staging.bkdash.example` |
| `config/prod.json` | production | `https://api.bkdash.example` |

## Build and containers

The project produces Android APKs. There are no server containers in this
repository; the backend runs in Docker Compose or Kubernetes.

Build a debug APK:

```bash
cd apps/customer
flutter build apk --debug --flavor dev --dart-define-from-file=../../config/dev.json
```

Build an unsigned local release APK:

```bash
cd apps/staff
flutter build apk --release --flavor prod \
  --dart-define-from-file=../../config/prod.json \
  --obfuscate --split-debug-info=../../build/symbols/staff
```

Output path: `apps/<app>/build/app/outputs/flutter-apk/`. Release builds use
R8 minification and resource shrinking. With no local `android/key.properties`,
the release build uses the debug key; CI always signs with the upload key and
refuses to publish otherwise.

The `android` CI job builds dev debug and dev release APKs for both apps,
checks 16 KB page alignment, and uploads a size report.

## Release versions

Each app releases on its own tag:

| App | Tag format | Example |
|---|---|---|
| Customer | `customer-vX.Y.Z` | `customer-v1.4.0` |
| Staff | `staff-vX.Y.Z` | `staff-v1.4.0` |

Create a release by pushing a tag:

```bash
git tag customer-v1.4.0
git push origin customer-v1.4.0
```

Or run the **Release** workflow manually and pick the app and version.

The release workflow:

1. resolves the app and validates `X.Y.Z`;
2. writes `google-services.json` from repository secrets;
3. writes the upload keystore and `key.properties` from secrets;
4. builds a signed, obfuscated `prod` APK with `--split-debug-info`;
5. verifies the APK signature has `CN=Bkdash` using `apksigner`;
6. creates a size report;
7. uploads Crashlytics symbols when configured;
8. publishes the APK to `<DISTRIBUTION_URL>/<app>/<version>/bkdash-<app>-<version>.apk` when configured;
9. uploads the APK, size report and symbols as workflow artifacts.

Required repository secrets:

| Secret | Purpose |
|---|---|
| `KEYSTORE_BASE64` | Base64 of the upload keystore |
| `KEYSTORE_PASSWORD` | Keystore password |
| `KEY_ALIAS` | Key alias |
| `KEY_PASSWORD` | Key password |
| `GOOGLE_SERVICES_JSON_CUSTOMER` | Base64 of the customer `google-services.json` |
| `GOOGLE_SERVICES_JSON_STAFF` | Base64 of the staff `google-services.json` |

Optional secrets: `DISTRIBUTION_URL`, `DISTRIBUTION_TOKEN`, `FIREBASE_TOKEN`,
`CRASHLYTICS_APP_ID_CUSTOMER`, `CRASHLYTICS_APP_ID_STAFF`.

Keystore generation and rotation are described in
[`docs/platform/docs/release/android-signing.md`](docs/platform/docs/release/android-signing.md).
The release checklist is in
[`docs/platform/docs/release/release-checklist.md`](docs/platform/docs/release/release-checklist.md).

Rollback: stop distribution, keep `minAppVersion` unchanged or lower, and
publish the previous signed APK as the next version. The update gate cannot
force a downgrade.

## Contract workflow

The backend is the source of truth. This repository pins a copy in
`contracts/` so CI does not need the sibling checkout:

```bash
dart run tool/sync_contract.dart ../bkdash_backend
dart run tool/check_contract.dart
dart run tool/gen_error_codes.dart
dart run tool/gen_error_codes.dart --check
```

`contracts/contract.lock.json` records the backend commit, contract version,
counts and SHA-256 of each file. Do not hand-edit files in `contracts/` or the
generated API client. See [`contracts/README.md`](contracts/README.md).

## Security

- **Transport:** staging and production builds use HTTPS; cleartext traffic is
  allowed only by the debug network security config.
- **Tokens:** access and refresh tokens live in secure device storage; the
  secure cache uses an encrypted box. Tokens, OTPs and personal data are
  redacted from logs and crash breadcrumbs; CI scans for PII in logs.
- **App lock:** staff can enable device-credential or biometric lock on cold
  start and after a timeout.
- **Authorization:** permissions in the JWT drive the UI; the server remains
  the authority and 403 responses show a permission message.
- **Release hardening:** R8 minification, resource shrinking, obfuscation with
  split debug info, signed release checks, no debug key in CI releases.
- **Supply chain:** dependency audit workflow, dependency update workflow,
  secret scan workflow, custom checks for no binary floats in money paths,
  package boundaries, generated code freshness and accessible names.

## Availability

- **Offline support:** catalog data is cached in a local Drift database;
  connectivity changes drive an offline banner and disable online-only actions.
  The real offline signal is a failed request.
- **Resilience:** the shared HTTP stack handles token refresh, retries and
  error mapping; localisation covers Arabic RTL and English.
- **Updates:** `GET /v1/config` drives soft or hard update prompts through
  `minAppVersion` and `latestAppVersion`.
- **Observability:** PII-free diagnostics screen with correlation ids and
  optional Crashlytics reporting; symbols are uploaded for each release.
- **Startup recovery:** dev builds accept a runtime server address override;
  staging and production ignore it.

## Checks and CI/CD

Local checks:

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
dart run tool/check_boundaries.dart
dart run tool/check_contract.dart
dart run tool/gen_error_codes.dart --check
flutter test
```

GitHub Actions workflows:

| Workflow | Trigger | Purpose |
|---|---|---|
| `ci.yml` | Pull request and main | contract checks, format, analyze, boundaries, codegen freshness, float and PII scans, coverage floors, API client regeneration check, Android builds for both apps, 16 KB alignment, size report |
| `release.yml` | `customer-v*` / `staff-v*` tag or manual | signed, obfuscated release APK per app, signature check, symbols, optional distribution |
| `nightly-e2e.yml` | Schedule / manual | end-to-end journeys against staging |
| `dependencies.yml` | Schedule | dependency update checks |
| `secrets.yml` | Pull request / push | secret scanning |

CI pins Flutter 3.47.9 and Java 17. Coverage floors are enforced per package and
per app.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `Gradle build failed to produce an .apk file` | Unflavored `flutter run` | Use `.\run.cmd`, an IDE **dev** configuration, or pass `--flavor dev --dart-define-from-file=../../config/dev.json` |
| Phone requests fail but emulator works | `10.0.2.2` is the emulator host alias, or Windows Firewall blocks the LAN port | Use `run_dev.cmd` with the phone on ADB (automatic `adb reverse`), or allow TCP 8081 inbound for LocalSubnet and use `-Transport lan` with `config/dev-custom.json` |
| “We could not read the service configuration” | Gateway is not reachable at the compiled origin, or an old saved dev address is unreachable | Check `curl http://localhost:8081/v1/config`, start the Compose gateway, reconnect the phone with ADB so `run_dev.cmd` uses `adb reverse`, or use the dev server address field. A stale saved dev address is cleared automatically once the compiled origin works |
| `POST /v1/auth/refresh failed (server)` repeats in the console | Gateway answers 502 because Auth cannot reach PostgreSQL | Check `docker ps` / `docker logs bkdash-postgres`; recreate Postgres with `docker compose --profile apps up -d --force-recreate --no-deps postgres` from `bkdash_backend/deploy/compose`, then relaunch the app |
| `pub get` returns 403 | pub.dev rate limit | Wait a few minutes and retry. Do not run `flutter pub cache repair` as routine maintenance |
| SDK XML version warning | SDK tools and platform packages differ | Non-fatal; update Android Studio and command-line tools together |

## Documentation

- [`contracts/README.md`](contracts/README.md) — pinned contract bundle
- [`docs/platform/`](docs/platform/README.md) — shared foundation and release plan
- [`docs/customer-app/`](docs/customer-app/README.md) — customer app plan
- [`docs/staff-app/`](docs/staff-app/README.md) — staff app plan
- [`docs/platform/docs/release/release-checklist.md`](docs/platform/docs/release/release-checklist.md) — release checklist
- [`../bkdash_backend/README.md`](../bkdash_backend/README.md) — backend platform
