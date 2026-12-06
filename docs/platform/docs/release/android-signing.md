# Android signing (P2.8)

ADR-006: one upload keystore for the project, kept **only** in GitHub Actions
secrets and in an offline copy. The repository contains neither the keystore nor
`key.properties`; `.gitignore` refuses both.

## Generate the keystore (once)

Needs the JDK (`keytool`). Run from the repository root:

```bash
KEYSTORE_PASSWORD='choose-a-long-password' \
KEY_PASSWORD='choose-another-one' \
./tool/generate_keystore.sh build/keystore
```

It writes `build/keystore/upload-keystore.jks` and
`build/keystore/keystore.base64`, then prints the four secrets to create. Copy
the `.jks` somewhere offline (a sealed envelope, an encrypted drive) before
deleting `build/keystore`. Losing it means every future install has a new
signature and cannot update the old one.

## Add the secrets

Settings → Secrets and variables → Actions → New repository secret:

| Secret | Where it comes from |
|---|---|
| `KEYSTORE_BASE64` | contents of `build/keystore/keystore.base64` |
| `KEYSTORE_PASSWORD` | the store password you chose |
| `KEY_ALIAS` | `upload` (or `KEY_ALIAS` you passed) |
| `KEY_PASSWORD` | the key password you chose |

Optional, for distribution and symbols:

| Secret | Meaning |
|---|---|
| `DISTRIBUTION_URL` | base URL of the factory APK server |
| `DISTRIBUTION_TOKEN` | bearer token the server expects |
| `FIREBASE_TOKEN` | from `firebase login:ci` |
| `CRASHLYTICS_APP_ID_CUSTOMER` / `_STAFF` | the Firebase Android app ids |

## How CI signs

`release.yml` writes `apps/<app>/android/key.properties` and
`apps/<app>/android/app/upload-keystore.jks` from the secrets, then runs:

```bash
flutter build apk --release --flavor prod \
  --dart-define-from-file=../../config/prod.json \
  --build-name=1.4.0 --build-number="$GITHUB_RUN_NUMBER" \
  --obfuscate --split-debug-info=../../build/symbols/<app>
```

Gradle's `release` build type reads `android/key.properties` (see
`apps/*/android/app/build.gradle.kts`), enables R8 and resource shrinking, and
falls back to the debug key only when the file is absent — the release workflow
checks that the resulting APK carries `CN=BKDash` and refuses to publish
otherwise.

## Release a version

```bash
git tag customer-v1.4.0
git push origin customer-v1.4.0
```

or run **Release** with `app`/`version` from the Actions tab. The artefact and
the split-debug-info are attached to the run; when `DISTRIBUTION_URL` is set the
APK is also uploaded to `<url>/<app>/<version>/bkdash-<app>-<version>.apk`.

## Rotation

1. Generate a new keystore and update the four secrets.
2. Because Android identifies updates by signature, a rotated key needs a new
   application id or Google Play's key rotation (not used here). Coordinate with
   the factory before rotating; for the current internal channel, plan a
   reinstall window.
