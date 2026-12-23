# Bkdash Staff App

![Flutter](https://img.shields.io/badge/Flutter-3.47.9-02569B?logo=flutter&logoColor=white)
![Android](https://img.shields.io/badge/Android-API%2024--36-3DDC84?logo=android&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Crashlytics%20%2B%20FCM-FFCA28?logo=firebase&logoColor=black)

The permission-driven staff Android app for the Bkdash factory ERP. Owner,
managers and staff use it to run daily factory operations and accounting.

## Features

- Passwordless email OTP login and optional biometric or device-credential lock.
- Permission-driven navigation: screens and actions follow the JWT permissions;
  the server stays the authority.
- Dashboard with key figures, currency toggle and action queues.
- Sales: customers, price lists, orders, invoices, cash sale, payments, returns
  and statements.
- Inventory: items, categories, tank specs, stock balances, ledger, adjustments,
  stocktake and item images (camera or gallery; uploads require configured
  backend image storage).
- Procurement: suppliers, purchase invoices and supplier payments.
- Production: recipes/BOMs, production runs, equipment and fuel usage.
- HR: workers, attendance, advances, deductions and payroll.
- Finance: accounts, expenses, transfers, exchange rates and reports.
- User administration and customer approval.
- Arabic (default, RTL) and English, light and dark themes, text scaling.
- Offline hints, cached data, diagnostics screen and optional Crashlytics and
  FCM push notifications.

## Run

From this folder, with a USB phone connected:

```powershell
.\run.cmd
```

From the workspace root:

```powershell
tool\run_dev.cmd -App staff -Target usb
tool\run_dev.cmd -App staff -Target emulator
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

Push a tag `staff-vX.Y.Z`. The release workflow builds a signed, obfuscated
`prod` APK and optionally publishes it to the factory APK server. See
[`../../README.md#release-versions`](../../README.md#release-versions) for the
required secrets and the release checklist.

## Configuration

Flavors: `dev` (`com.bkdash.tanks.staff.dev`), `staging`
(`com.bkdash.tanks.staff.staging`), `prod` (`com.bkdash.tanks.staff`).
API origins live in `config/*.json` at the workspace root.

## More

- [`../../README.md`](../../README.md) — workspace overview, packages, CI
- [`../../docs/staff-app/README.md`](../../docs/staff-app/README.md) — plan
- [`../bkdash_backend/README.md`](../../../bkdash_backend/README.md) — backend
