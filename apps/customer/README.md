# Bkdash Customer App

![Flutter](https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-API%2024--36-3DDC84?logo=android&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Crashlytics%20%2B%20FCM-FFCA28?logo=firebase&logoColor=black)

The wholesale customer Android app for the Bkdash factory ERP. Customers sign in
with an email OTP, see their own prices, place orders, track them and read their
account statement.

## Features

- Passwordless email OTP registration and login.
- Account states: not provisioned, pending approval, active, blocked.
- Catalog with the customer's price list and availability.
- Order creation, order history and cancellation within the allowed states.
- Account statement in SYP and USD with exact decimal strings.
- In-app notifications for order status changes.
- Account deletion request with safety checks.
- Arabic (default, RTL) and English, light and dark themes.
- Offline catalog cache and offline state banner.
- Optional push notifications and Crashlytics reporting.
- Dev-only runtime server address override on the startup error screen.
- Update prompt driven by `minAppVersion` from `GET /v1/config`.

## Run

From this folder, with a USB phone connected:

```powershell
.\run.cmd
```

From the workspace root:

```powershell
tool\run_dev.cmd -App customer -Target usb
tool\run_dev.cmd -App customer -Target emulator
```

Or run Flutter directly:

```bash
flutter run --flavor dev --dart-define-from-file=../../config/dev.json
```

The flavor is mandatory. The dev config expects the backend gateway on port
8081.

## Build

```bash
flutter build apk --debug --flavor dev --dart-define-from-file=../../config/dev.json
flutter build apk --release --flavor prod --dart-define-from-file=../../config/prod.json
```

## Release

Push a tag `customer-vX.Y.Z`. The release workflow builds a signed, obfuscated
`prod` APK and optionally publishes it to the factory APK server. See
[`../../README.md#release-versions`](../../README.md#release-versions) for the
required secrets and the release checklist.

## Configuration

Flavors: `dev` (`com.bkdash.tanks.customer.dev`), `staging`
(`com.bkdash.tanks.customer.staging`), `prod` (`com.bkdash.tanks.customer`).
API origins live in `config/*.json` at the workspace root.

## More

- [`../../README.md`](../../README.md) — workspace overview, packages, CI
- [`../../docs/customer-app/README.md`](../../docs/customer-app/README.md) — plan
- [`../bkdash_backend/README.md`](../../../bkdash_backend/README.md) — backend
