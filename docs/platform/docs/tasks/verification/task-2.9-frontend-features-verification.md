# Task 2.9 — Frontend feature additions: verification log

Date: 2026-12-22. Branch: `feat/frontend-cold-start-critical-path`.

Scope: push notification permission UX and tap routing in both apps, App Links
association and cold-start deep link handling, customer soft-update parity, and
field request-timing telemetry. Deployment steps that need a real Firebase
project, domain and signing key are documented in
[`release/app-links.md`](../../release/app-links.md).

## What changed

### Push notifications

- Both apps already declare `firebase_messaging`; `POST_NOTIFICATIONS` is now
  also declared for Android 13+ in both main manifests.
- `apps/*/lib/features/notifications/application/push_permission_controller.dart`
  and `domain/push_permission.dart`: a `PushPermissionGateway` seam over
  `FirebaseMessaging` (OS status, request, persisted "Not now" per environment)
  and an async controller with `PushPermissionState.shouldPrompt`. A grant
  resyncs device registration for the current session; a missing or failing
  gateway reports `unavailable` and never prompts.
- Push registration no longer calls `requestPermission()` on its own: it reads
  `getNotificationSettings()` and registers only when permission is already
  granted/provisional. The priming prompt and Settings action own the OS
  request.
- `apps/customer/lib/app/shell.dart` and
  `apps/staff/lib/features/navigation/presentation/staff_shell.dart`: a
  dismissible priming dialog (key `notifications_permission_prompt`) shows once
  per run when the OS has not asked and the user has not declined.
- Both Settings screens show a Notifications section with on/off/blocked copy
  and an "enable" action when permission is not granted.
- `apps/*/lib/features/notifications/application/notification_tap_sync.dart` and
  `domain/notification_tap.dart`: taps from a terminated state
  (`getInitialMessage`) and while running (`onMessageOpenedApp`) are parsed and
  sent through the app router, never straight to a screen. Customer
  `ORDER_STATUS_CHANGED` opens `/order/<id>` and `CUSTOMER_APPROVED` refreshes
  `/me` and opens `/orders`; staff `ORDER_REQUESTED` opens
  `/sales/orders/<id>` and `INVOICE_REJECTED` opens `/sales/invoices/<id>`.
  Malformed payloads and ids are rejected. `notificationTapSyncProvider` is
  watched by both app roots.

### App Links and cold-start deep links

- `AppEnvironment.appLinkHost` gives the host per flavor
  (`dev/staging/prod.bkdash.example`), mirrored by an `appLinkHost` manifest
  placeholder in both `build.gradle.kts` files.
- Both Android manifests declare `autoVerify="true"` `https` VIEW filters for
  only the notification destinations (`/order/`, `/orders` for customer;
  `/sales/orders/`, `/sales/invoices/` for staff).
- `AppRoutes.isTrustedLinkUri` / `coldStartLocation` (both apps) validate the
  scheme, host, absence of user info, port and an allowed signed-in destination
  on cold start and on warm links. The router uses the trusted cold-start
  location as `initialLocation` with `overridePlatformDefaultLocation: true`,
  so a forged host or an unknown path starts the app normally.
- `docs/platform/docs/release/app-links.md` and
  `assetlinks.template.json` document the route contract, per-flavor hosts,
  `assetlinks.json` publishing and verification commands. There is no `ios/`
  project, Team ID or Apple account in this repository; the document records
  the missing Universal Links file and what an iOS app would need.
- iOS Universal Links remain a documented deployment gap, not wired code.

### Soft-update parity

- `apps/customer/lib/app/shell.dart` now mirrors the staff S9.2 soft-update
  prompt: a one-per-run dismissible dialog (key `update_soft_prompt`) when
  `/v1/config` returns a `latestAppVersion` newer than the build while
  `minAppVersion` does not force a hard gate. The customer Settings About card
  already shows the available-version row; both apps keep it.

### Field request timings

- `packages/api_client/lib/src/http/request_timing_interceptor.dart`: a bounded
  in-process rolling window per method + normalised route (query, fragment,
  UUIDs, numeric and prefixed ids replaced with `{id}`), with nearest-rank p50
  and p95. The interceptor records every response and error and logs a PII-free
  summary line every 25 records to the existing logger (Crashlytics breadcrumb
  in release). No third-party analytics/performance SDK is added (design/01
  forbids one in v1).
- `BkdashHttp` owns a `RequestTimingMetrics` and exposes `timings`;
  `DiagnosticsReport.requestTimings` renders the slowest endpoints in the
  diagnostics screen and the shared support text. Both apps' diagnostics
  launchers read `http.timings.top()`.

### Tests

- `apps/customer/test/features/notifications/notification_tap_test.dart` and the
  staff equivalent (4 each): payload parsing, longest valid id and rejected
  malformed/unknown payloads.
- `apps/customer/test/features/notifications/push_permission_controller_test.dart`
  and the staff equivalent (5 each): not-determined state, grant request,
  persisted "Not now", missing gateway and failing read fallback.
- `apps/customer/test/app/notifications_test.dart` (6) and the staff equivalent
  (6): priming dialog, "Not now", "Turn on", Settings blocked-to-granted flow,
  launch/running tap routing, gate refresh and permission/unknown-payload
  guards.
- `apps/customer/test/app/deep_link_cold_start_test.dart` (4) and staff
  equivalent (4): trusted App Link for signed-in and signed-out users,
  untrusted host and path-only launch routes.
- `apps/customer/test/route_redirect_test.dart` and
  `apps/staff/test/app/route_redirect_test.dart`: new unit group for
  `coldStartLocation`/`isTrustedLinkUri` (3 each).
- `apps/customer/test/app/soft_update_test.dart` (2): dismissible prompt once
  per run, Settings version row, no prompt without a newer build.
- `apps/customer/test/app/diagnostics_timings_test.dart` and staff equivalent
  (1 each): diagnostics shows collected p50/p95 lines.
- `packages/api_client/test/http/request_timing_test.dart` (9): normalisation,
  rolling window, p50/p95, eviction, top/clear, successful/error requests and
  the periodic log line.
- `packages/core/test/diagnostics_report_test.dart` (1 new) and
  `packages/design_system/test/diagnostics_view_test.dart` (1 new): timings in
  the report and the rendered screen.

## Verification gates actually run

| Gate | Command | Result |
|---|---|---|
| format | `dart format --output=none --set-exit-if-changed` on all changed Dart files | clean (49 files, 0 changed) |
| diff whitespace | `git diff --check` | clean |
| customer analyze | `flutter analyze --no-pub --fatal-infos lib test` in `apps/customer` | No issues found |
| staff analyze | `flutter analyze --no-pub --fatal-infos lib test` in `apps/staff` | No issues found |
| api_client analyze | `flutter analyze --no-pub --fatal-infos lib test` in `packages/api_client` | No issues found |
| core analyze | `flutter analyze --no-pub --fatal-infos lib test` in `packages/core` | No issues found |
| design_system analyze | `flutter analyze --no-pub --fatal-infos lib test` in `packages/design_system` | No issues found |
| l10n analyze | `flutter analyze --no-pub --fatal-infos lib test` in `packages/l10n` | No issues found |
| customer new tests | `flutter test --no-pub test/features/notifications test/app/notifications_test.dart test/app/deep_link_cold_start_test.dart test/app/soft_update_test.dart test/app/diagnostics_timings_test.dart test/route_redirect_test.dart` | **62 passed** |
| staff new tests | `flutter test --no-pub test/features/notifications test/app/notifications_test.dart test/app/deep_link_cold_start_test.dart test/app/diagnostics_timings_test.dart test/app/route_redirect_test.dart` | **46 passed** |
| customer regression | `flutter test --no-pub test/app_test.dart test/features/preferences/settings_test.dart test/first_run_test.dart test/app/notifications_test.dart` | **42 passed** |
| staff regression | `flutter test --no-pub test/app/notifications_test.dart test/app_test.dart test/features/preferences/settings_s9_2_test.dart test/features/preferences/settings_test.dart test/features/navigation/navigation_test.dart` | **32 passed** |
| package tests | `flutter test --no-pub` for `request_timing_test.dart` (9), core diagnostics (5), design system diagnostics (6), l10n (50) | all passed |
| boundaries | `dart run tool/check_boundaries.dart` | pass: 11 workspace packages |
| observability | `dart run tool/check_observability.dart` | pass: both apps install Crashlytics and global error handlers |
| PII logs | `dart run tool/check_pii_logs.dart` | pass |

## Not verified here

- Real FCM delivery, the OS permission dialog and tap routing from a real
  terminated/background app: covered with fake `PushPermissionGateway` and
  `NotificationTapSource` seams; this needs a build with a real
  `google-services.json` on a device (steps in `app-links.md`).
- Real Android App Links verification (`adb shell pm get-app-links`) and
  published `assetlinks.json`: requires the final domain and upload-key
  fingerprint. Unit tests cover the placeholder hosts only.
- iOS Universal Links: no iOS project, Team ID or Apple account exists in this
  repository.
- Firebase Performance/Crashlytics field dashboards: not used; timings stay in
  the app's diagnostics report and log breadcrumbs. Real p95s from devices
  require a released build with a configured Firebase project.
