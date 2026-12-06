# Release checklist (P2.8)

Copy this into the release PR or the tag's notes and tick every line. A release
that skips a line is a release whose failure has no owner.

## Before tagging

- [ ] `main` is green: format, analyze, boundaries, tests, Android builds, OSV,
      gitleaks.
- [ ] The contract in `contracts/` matches the backend the build talks to
      (`dart run tool/check_contract.dart`).
- [ ] `GET /v1/config` on the target deployment answers; note its
      `contractVersion` and `minAppVersion`/`latestAppVersion` (when present).
- [ ] The version follows `major.minor.patch`; the tag is
      `customer-vX.Y.Z` or `staff-vX.Y.Z`.
- [ ] New permissions or error codes are in the generated catalogue; no screen
      branches on a message string.
- [ ] Money still crosses the app as strings (`check_no_double.dart`).
- [ ] Privacy/data-safety statements are unchanged, or updated in the store
      listing if one exists.

## Build

- [ ] Run **Release** (or push the tag). The workflow builds `prod`, obfuscates
      with `--split-debug-info`, signs with the upload key and verifies
      `CN=BKDash`.
- [ ] The size report is within the baseline (design/08); a regression names
      the culprit in the PR.
- [ ] The APK installs over the previous release on a real device (`adb install
      -r`), and the app opens.
- [ ] The split-debug-info and the APK are attached to the run.
- [ ] With `FIREBASE_TOKEN`/`CRASHLYTICS_APP_ID_*` set, the symbols uploaded
      without error; a forced crash from this build arrives symbolicated (P2.7's
      open gate).

## Smoke test on the device

- [ ] Cold start, environment badge correct, diagnostics screen opens and
      copies the report.
- [ ] Sign in with a real OTP account; the token refresh survives a 15-minute
      background pause.
- [ ] One read screen loads, one state-changing action succeeds, and the action
      carries an idempotency key (network log).
- [ ] Airplane mode: the app shows the offline state, no crash, no token in the
      log.
- [ ] Arabic and English, light and dark, text scale 1.3.
- [ ] A 403 shows the permission message, a 429 shows the retry delay, a 5xx
      shows the support code.

## Publish

- [ ] The APK reached the factory server at
      `<url>/<app>/<version>/bkdash-<app>-<version>.apk`.
- [ ] `minAppVersion` is raised only if this build is now mandatory; the update
      gate was checked with that value.
- [ ] The distribution message names the version, the URL and what changed.

## Rollback

- [ ] Keep the previous APK and its symbols for at least one release cycle.
- [ ] If a bad build ships: stop distribution, lower/keep `minAppVersion`, and
      publish the previous signed APK as the next version (the update gate
      cannot force a downgrade).
- [ ] Record the incident with the correlation ids from the diagnostics screen.
