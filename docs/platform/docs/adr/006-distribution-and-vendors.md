# ADR 006 — Distribution channel and third-party vendors
**Status:** Accepted (2026-12-06) — decides P2.7/P2.8
## Context
The factory is in Damascus; availability of Google/Apple services, store accounts
and vendors for crash/push may be restricted or change. This was not verified.
The apps are Android-only for now (no macOS host, ADR-004), so iOS signing is out
of scope until a Mac exists.

## Decision
- **Crash reporting: Firebase Crashlytics**, always behind
  `CrashReporter` (`packages/observability`). A build without
  `google-services.json` keeps `NoopCrashReporter`; the adapter and the symbol
  upload are wired but inert until the Firebase project exists.
- **Distribution: a signed APK served from the factory's own server.** CI
  produces the signed artefact and the update gate uses `minAppVersion`; no
  store account is required to ship an internal version. Google Play is not a
  dependency of the release path.
- **Signing: one upload keystore generated for the project**, stored only in
  GitHub Actions secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`,
  `KEY_ALIAS`, `KEY_PASSWORD`). The generation steps are in
  `docs/platform/docs/release/android-signing.md`; the key never enters the
  repository.
- **Push stays optional** (P0.7) and is not part of this decision.

## Consequences
- `google-services.json` is needed per app before Crashlytics collects a
  report; `FIREBASE_TOKEN` and `CRASHLYTICS_APP_ID` are needed for the
  `upload_symbols` CI job. All three are secrets, never files in the repository.
- Reachability of `firebasecrashlytics.com` from the factory network must be
  checked before the first release that enables collection. If it is blocked,
  the `CrashReporter` seam allows a vendor swap without touching a screen.
- The update gate works for every channel because it reads `minAppVersion`
  from `/v1/config`; until backend P0.4 sends that field, the gate stays
  disabled and its decision is covered by a fake-config test.

## Alternatives considered
Google Play internal testing (needs an account and service credentials); Firebase
App Distribution (also depends on Google services); MDM (no managed fleet yet);
Sentry/GlitchTip (not chosen; the interface keeps the door open).
