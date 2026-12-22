# Deep links, App Links and notifications (audit 2.9)

The two apps accept cold-start deep links and notification taps. This page
lists what is wired in the repository and what must be supplied by the
deployment (real domain, signing certificate, Firebase project) before release.

## Route contract

| App | In-app destination | App Link path | Source |
|---|---|---|---|
| Customer | `/order/<orderId>` | `https://<host>/order/<orderId>` | `ORDER_STATUS_CHANGED` push (`orderId`) |
| Customer | `/orders` | `https://<host>/orders` | `CUSTOMER_APPROVED` push refreshes `/me` and opens Orders |
| Staff | `/sales/orders/<orderId>` | `https://<host>/sales/orders/<orderId>` | `ORDER_REQUESTED` push (`orderId`) |
| Staff | `/sales/invoices/<invoiceId>` | `https://<host>/sales/invoices/<invoiceId>` | `INVOICE_REJECTED` push (`invoiceId`) |

Payloads carry only the type and the id (`bkdash_backend/apps/notification`).
The parsers (`apps/*/lib/features/notifications/domain/notification_tap.dart`)
reject an unknown type, a missing id, whitespace, slashes and ids longer than
128 characters.

Every tap goes through the app router, never directly to a screen:

- signed out → Welcome/Login carry the target as `from`; after sign-in the
  target opens;
- customer gate (`/preparing`, `/pending`, `/blocked`) keeps its screen and
  carries `from`; a `CUSTOMER_APPROVED` tap also re-reads `/me`;
- staff role and per-module permissions still apply (`not-allowed` when the
  claim is missing);
- unknown app routes keep the router's not-found screen.

## Hosts per flavor

The host is a placeholder until the real domain exists (ADR-004), matching
`AppEnvironment.appLinkHost` and the `appLinkHost` manifest placeholder in
`apps/*/android/app/build.gradle.kts`:

| Flavor | `appLinkHost` | Packages |
|---|---|---|
| `dev` | `dev.bkdash.example` | `com.bkdash.tanks.customer.dev`, `com.bkdash.tanks.staff.dev` |
| `staging` | `staging.bkdash.example` | `com.bkdash.tanks.customer.staging`, `com.bkdash.tanks.staff.staging` |
| `prod` | `bkdash.example` | `com.bkdash.tanks.customer`, `com.bkdash.tanks.staff` |

Both manifests declare `android:autoVerify="true"` intent filters for `https`
and `VIEW`/`DEFAULT`/`BROWSABLE` with only the paths in the table above. The
Flutter router (`AppRoutes.coldStartLocation` / `isTrustedLinkUri`) re-checks
the scheme, host, absence of user info, and path on cold start and on warm
links, so an explicit intent to another host is dropped to the splash.

## Android App Links association file (deployment task)

Android verifies app-link ownership by fetching
`https://<host>/.well-known/assetlinks.json` with status 200,
`Content-Type: application/json`, no redirect and no authentication. A ready
template is in [`assetlinks.template.json`](assetlinks.template.json); replace every
`REPLACE_WITH_*` placeholder.

1. Build the signed release APK with the upload key (`KEYSTORE_*` secrets, see
   [`android-signing.md`](android-signing.md)).
2. Read the certificate SHA-256 fingerprint from the keystore (or from Play App
   Signing if Google holds the key):

   ```bash
   keytool -list -v -keystore build/keystore/upload-keystore.jks \
     -alias upload | grep SHA256
   ```

   Without the keystore, read it from the installed APK's signing block:

   ```bash
   apksigner verify --print-certs build/app/outputs/flutter-apk/app-prod-release.apk
   ```

3. Publish one `assetlinks.json` per host (prod, staging and dev are separate
   hosts) listing the two package ids for that flavor with their fingerprints.
   Keep the relation `delegate_permission/common.handle_all_members`.
4. Verify from a host machine:

   ```text
   https://digitalassetlinks.googleapis.com/v1/statements:list?source.web.site=https://bkdash.example&relation=delegate_permission/common.handle_all_members
   ```

   and on a device with the release build installed:

   ```bash
   adb shell pm get-app-links com.bkdash.tanks.customer
   adb shell pm verify-app-links --re-verify com.bkdash.tanks.customer
   adb shell am start -a android.intent.action.VIEW \
     -d "https://bkdash.example/order/REPLACE_WITH_ORDER_ID"
   ```

   `get-app-links` must report `verified` for `bkdash.example` for the customer
   package and for the staff package on its host. Repeat for `/orders`,
   `/sales/orders/<id>` and `/sales/invoices/<id>`.

If the real domain differs from `*.bkdash.example`, change it in
`AppEnvironment.appLinkHost` and the `appLinkHost` placeholders in both
`build.gradle.kts` files together, and update this document and
`assetlinks.template.json`. Unit tests cover the placeholder hosts only.

## iOS Universal Links

Not present in this repository: ADR-006 ships Android only and there is no
`ios/` project, Team ID or Apple Developer account. No
`apple-app-site-association` file is served or committed. If an iOS app is
added later, create `apps/customer/ios/Runner/Runner.entitlements` (and the
staff equivalent) with `com.apple.developer.associated-domains` =
`applinks:<host>`, serve
`https://<host>/.well-known/apple-app-site-association` with `applinks` details
(`appIDs` = `<TeamID>.<bundleId>`, paths `/order/*`, `/orders`, and the staff
paths), and test cold start from a real link.

## Firebase push setup (deployment task)

The code reads `google-services.json` only at Gradle build time and never
commits it (CI writes it from secrets). To exercise push end to end:

1. Register the flavor application ids above in the Firebase project, enable
   FCM and configure the backend's service account/APNs credentials.
2. Install a build with a real `google-services.json` on an Android 13+ device.
3. Verify the permission UX: the priming dialog appears once after sign-in when
   the OS has not asked; "Not now" is remembered; Settings → Notifications
   shows the state and lets the user ask again; a grant registers the device
   (`POST /v1/devices`) without a restart.
4. Verify tap routing for each payload type in the route table above from
   terminated, background and signed-out states.

The repository tests exercise the payload parser, the tap seam, the permission
gateway seam, the priming dialog, settings state and cold-start links with
fakes; real FCM delivery and real domain verification remain staged-device
checks.
