#!/usr/bin/env bash
# Fails when an APK's native libraries are not 16 KB page aligned.
#
#   bash tool/check_apk_alignment.sh apps/customer/build/app/outputs/flutter-apk/app-dev-release.apk
#
# Google Play requires 16 KB alignment for apps that ship native code. The
# Flutter engine supports it; the risk is a plugin that bundles an old .so, so
# this runs on the release APK in CI, not on the debug build.
set -euo pipefail

apk=${1:?usage: tool/check_apk_alignment.sh path/to/app.apk}
if [ ! -f "$apk" ]; then
  echo "APK not found: $apk" >&2
  exit 66
fi

find_zipalign() {
  if command -v zipalign >/dev/null 2>&1; then
    command -v zipalign
    return
  fi

  local sdk=${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}
  if [ -n "$sdk" ] && [ -d "$sdk/build-tools" ]; then
    local latest
    latest=$(find "$sdk/build-tools" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort -V | tail -1)
    if [ -n "$latest" ] && [ -x "$sdk/build-tools/$latest/zipalign" ]; then
      echo "$sdk/build-tools/$latest/zipalign"
      return
    fi
  fi

  echo "zipalign not found; set ANDROID_HOME or install Android build-tools" >&2
  exit 66
}

zipalign=$(find_zipalign)
echo "Checking 16 KB alignment: $apk"
"$zipalign" -c -P 16 -v 4 "$apk"
