#!/usr/bin/env bash
# Flutter 3.47.9 ships `packages/integration_test/android` in a state that
# cannot configure against this workspace:
#
#   - `build.gradle.kts` applies `com.android.tools.build:gradle:8.11.0`, an
#     older plugin than the app's 9.1.0. Both projects are configured in one
#     Gradle build, so the test module is aligned with the app, and its Gradle
#     properties opt out of the AGP 9 DSL migration exactly as
#     `apps/customer/android/gradle.properties` does.
#   - the test dependencies are open ranges (`androidx.test:runner:1.2+`,
#     `rules:1.2+`, `espresso-core:3.3+`). An open range asks Maven for
#     `maven-metadata.xml` and resolves a different build on every run; they
#     are pinned to the final versions of those lines.
#
# The script is idempotent. Remove it when the pinned Flutter SDK no longer
# needs the patch; the nightly workflow calls it before the emulator starts.
set -euo pipefail

flutter_root="${FLUTTER_ROOT:-$(dirname "$(dirname "$(command -v flutter)")")}"
build_file="$flutter_root/packages/integration_test/android/build.gradle.kts"
properties="$flutter_root/packages/integration_test/android/gradle.properties"

test -f "$build_file" || {
  echo "integration_test build file not found under $flutter_root" >&2
  exit 1
}

if grep -q 'com.android.tools.build:gradle:8.11.0' "$build_file"; then
  sed -i 's/com\.android\.tools\.build:gradle:8\.11\.0/com.android.tools.build:gradle:9.1.0/' "$build_file"
  echo "patched integration_test AGP pin to 9.1.0"
else
  echo "integration_test AGP pin already patched"
fi

sed -i \
  -e 's/androidx\.test:runner:1\.2+/androidx.test:runner:1.5.2/' \
  -e 's/androidx\.test:rules:1\.2+/androidx.test:rules:1.5.0/' \
  -e 's/androidx\.test\.espresso:espresso-core:3\.3+/androidx.test.espresso:espresso-core:3.5.1/' \
  "$build_file"
echo "integration_test AndroidX test dependencies pinned"

grep -q '^android.newDsl=' "$properties" \
  || printf '\nandroid.newDsl=false\n' >> "$properties"
grep -q '^android.builtInKotlin=' "$properties" \
  || printf 'android.builtInKotlin=false\n' >> "$properties"
