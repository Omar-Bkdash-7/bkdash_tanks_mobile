# Bkdash Mobile — Implementation Plan Kit

Plan for the Flutter apps that sit on top of the Bkdash backend (NestJS, ~144 gateway routes, passwordless OTP auth, dual currency SYP/USD). It uses the same method that built the backend: **design → tasks → one task per PR → verification record**.

This folder is the root of the Flutter workspace. The backend it targets is the sibling repository `../bkdash_backend`; its frozen contract is pinned in [`contracts/`](contracts/README.md), copied from the backend's `docs/openapi/openapi.json` and `docs/openapi/error-codes.json`.

## Run it on Android

The workspace has product flavors (`dev`, `staging`, `prod`). An **unflavored**
`flutter run` is not supported: Gradle then looks for `assembleDebug`, which does
not exist, and Flutter reports that it could not find an APK. Always pass the
flavor and the matching config file.

The quickest path is the script. For a phone it detects the host's LAN address
and compiles it in; `-Transport adb-reverse` forces a tunnel and `127.0.0.1`
instead. It uses the built-in Windows PowerShell, so `pwsh` is not required:

```powershell
tool\run_dev.cmd -App customer -Target usb
tool\run_dev.cmd -App staff -Target emulator
```

Before launching, the script checks `GET /v1/config` through the origin it chose
and stops with the expected URL if the gateway is not there; pass
`-SkipBackendCheck` to launch anyway.

From an app folder the wrapper defaults to the USB phone:

```powershell
cd apps\customer
.\run.cmd
```

Or run Flutter directly (the command must name a flavor):

```powershell
cd apps/customer
flutter run --flavor dev --dart-define-from-file=../../config/dev.json          # emulator
flutter run --flavor dev --dart-define-from-file=../../config/dev-device.json   # USB, after adb reverse
```

A bare `flutter run` is now rejected by Gradle with the command to use, instead
of the misleading "Gradle build failed to produce an .apk file".

For a physical phone, `10.0.2.2` is not the host. The script uses the machine's
LAN address (for example `http://192.168.1.105:8081`); the phone must be on the
same Wi-Fi and the port must be allowed through Windows Firewall. If the network
isolates clients, run `adb reverse tcp:8081 tcp:8081` and pass
`-Transport adb-reverse` (or use `config/dev-device.json`, which points at
`127.0.0.1:8081`). `config/dev.json` expects the gateway on `8081`, the
`GATEWAY_PORT` in `../bkdash_backend/deploy/compose/.env` (the kind cluster owns
`8080`, so the two can run together). If your compose gateway is on another
port, pass `-Port <port>` to the script. To run the backend gateway from source,
use `npm run dev` in `../bkdash_backend` (or `npm run start:dev -- gateway`); it
loads `.env` when present and listens on `PORT` (default 3000). The compose
image remains the path that serves port 8081 to the mobile apps.

If the app still cannot read the configuration — an IDE launch, a stale APK, or
a phone on another network — the startup error screen in a **dev** build now
shows a **Server address** field. Enter the machine's LAN origin (for example
`192.168.1.105:8081`), tap **Use this server**, and the app stores it and
retries. The override survives a restart and is ignored by staging and
production builds; **Reset to build default** removes it.

In Android Studio, open `apps/customer` or `apps/staff` and choose the
**main.dart (dev)** run configuration. The **main.dart (dev, USB device)** one
uses the reverse-tunnel config; run `adb reverse tcp:8081 tcp:8081` once first.
Both
configurations pass the flavor and the config file, so the APK is produced under
`apps/<app>/build/app/outputs/flutter-apk/`.

In VS Code, open `bkdash.code-workspace` (or the `bkdash_frontend` folder),
choose **Customer (dev, USB phone)** / **Staff (dev, USB phone)** and press F5;
the `adb reverse` task runs first. The same configurations live in each app's
`.vscode/` folder, so opening `apps/customer` or `apps/staff` directly also
works. Pressing F5 on a bare generated "Dart & Flutter" configuration bypasses
the folder configs and is not supported. If the tunnel task cannot run on your
machine, launch the configuration anyway and use the startup screen's server
address field.

Build without running:

```bash
cd apps/customer
flutter build apk --debug --flavor dev --dart-define-from-file=../../config/dev.json
```

The same command works in `apps/staff`. CI builds both flavors this way.

> **SDK XML warning.** `Warning: SDK processing. This version only understands
> SDK XML versions up to 3 but an SDK XML file of version 4 was encountered` is
> emitted by the Android SDK tooling when the command-line tools and the
> installed platform packages come from different releases. It is not fatal;
> `flutter doctor` and the builds pass. Update Android Studio and the SDK
> command-line tools together when a newer package is available.

## When `pub get` fails

`flutter pub cache repair` is not a routine fix: it deletes and re-downloads
every hosted package. A burst of requests can make pub.dev answer `403`
(`Authentication error (403)`), and if the repair stops there the cache is left
with missing packages. In that state `dart pub token list` shows no token, so
there are no credentials to add. Wait a few minutes, then run
`flutter pub get` again; if it still fails, check the network/VPN and retry. A
solver message such as `riverpod_lint 3.2.0 which doesn't match any versions` is
a side effect of the same fetch failure — 3.2.0 is published.

## Contract workflow

The frontend never reads `../bkdash_backend` in CI. It reads the pinned bundle:

```bash
dart run tool/sync_contract.dart ../bkdash_backend  # after a backend contract change
dart run tool/check_contract.dart                   # CI and local check
dart run tool/gen_error_codes.dart                  # after a contract sync
dart run tool/gen_error_codes.dart --check          # CI staleness check
```

`contracts/contract.lock.json` records the backend commit, contract version,
counts and SHA-256 of each file. See [`contracts/README.md`](contracts/README.md).
The backend remains the source of truth; if the contract cannot express what a
screen needs, open a backend task instead of hand-editing the bundle or the
generated client.

## Structure

| Folder | What it is | When |
|---|---|---|
| `docs/platform/` | Backend readiness gate (P0), workspace/tooling/core (P1), API client, auth, design system, release plumbing (P2). Shared by both apps. | First |
| `docs/customer-app/` | Wholesale **customer** app: register/login by OTP, catalog with the customer's prices, orders, statement. Milestones C0–C5. | After P2 |
| `docs/staff-app/` | **Staff/admin** app, permission-driven: dashboard, sales, payments, inventory, procurement, production, HR/payroll, finance, user admin. Milestones S0–S9. | After P2 |

Each folder is self-contained (`docs/design`, `docs/tasks`, `docs/adr`). Task IDs are globally unique (`P*`, `C*`, `S*`), so cross-folder dependencies are written as plain IDs (e.g. `Depends on: P2.4`). `docs/platform/.kiro/steering` and `docs/platform/docs/prompts` apply to the whole repository.

The Flutter code itself is created by P1.1–P1.2 at the root of this folder, next to `docs/`: `apps/customer`, `apps/staff`, `packages/*` (Dart pub workspace).

## Why one workspace and two apps
Two separate apps is the right product split (different audiences, store listings, release cadence and security posture). But both need the same auth/token refresh, HTTP stack, money types, error mapping, localisation and design system. Duplicating them in two projects doubles maintenance and lets the apps drift in the riskiest code (money and tokens). So the shared foundation is planned once (in `docs/platform`) and built as packages in one **monorepo** (Dart pub workspace): `apps/customer`, `apps/staff`, `packages/*`. If you prefer two fully independent repositories, publish the packages privately and keep the same plans; only the dependency declarations change (ADR-001).

## Execution order
1. **P0** (backend gate) in the backend repository (`../bkdash_backend`). P0.1–P0.4 must pass before P2.1; P0.5 and P0.9 before the customer app’s C0.2.
2. **P1 → P2** (workspace, core, client, auth, design system).
3. **Walking skeleton** (end-to-end value early): `S0` + `S2.1–S2.4` (staff can approve customers and handle orders) in parallel with `C0–C3` (customer can order). Then continue by value in the exact order given in `docs/staff-app/docs/tasks/README.md`; customer C4–C5 in parallel.
4. Release each app on its own schedule (C5, S9).

## How to work one task
Open the task, paste `docs/platform/docs/prompts/task-prompt.md` filled with the task ID into your AI assistant, review the PR against the Definition of Done in `docs/tasks/00-conventions.md`, write `docs/tasks/verification/<id>-verification.md`, merge. One task = one PR. Never batch tasks.

## Ground rules (full text in each `00-conventions.md`)
- The OpenAPI contract is the only source of API truth; the client is generated, never hand-edited. If the API is insufficient, open a backend task — do not work around it in the app.
- Money and quantities are decimal **strings** end to end; never `double`.
- Every state-changing call carries an `Idempotency-Key`; every document edit carries its `version`.
- Arabic (RTL) is the default locale; English must also work.
- Permissions in the JWT drive the UI, the server remains the authority.

## What this kit does NOT claim
- No Flutter SDK was available while writing: nothing here was compiled or run. Package versions are **not pinned** — P1.1 pins them after checking pub.dev (Flutter 3.50 / Dart 3.14 were current at the time of writing).
- Backend behaviours marked **“to confirm”** are deliberately left as spike tasks (C0.2, S-tasks “Verify against staging”) instead of being guessed.
- Regional availability of Google/Apple services and store accounts is a business decision to settle early (ADR-006).
