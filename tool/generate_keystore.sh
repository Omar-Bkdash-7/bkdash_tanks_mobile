#!/usr/bin/env bash
# Generates the Android upload keystore for P2.8 (ADR-006).
#
# It writes two files next to where you run it — `upload-keystore.jks` and
# `keystore.base64` — and prints the values to add as GitHub secrets. Neither
# file belongs in the repository; `.gitignore` refuses both. Keep an offline
# copy of the keystore: losing it means a new application id for every install.
#
# Usage:
#   KEYSTORE_PASSWORD=... KEY_PASSWORD=... ./tool/generate_keystore.sh [output-dir]
#
# The passwords are read from the environment so they do not land in shell
# history. `keytool` ships with the JDK (JAVA_HOME/bin).
set -euo pipefail

out_dir="${1:-build/keystore}"
alias_name="${KEY_ALIAS:-upload}"
store_password="${KEYSTORE_PASSWORD:?set KEYSTORE_PASSWORD}"
key_password="${KEY_PASSWORD:-$store_password}"
dname="${KEY_DNAME:-CN=BKDash, OU=Mobile, O=BKDash, L=Damascus, C=SY}"

if [[ -e "$out_dir/upload-keystore.jks" ]]; then
  echo "refusing to overwrite $out_dir/upload-keystore.jks" >&2
  exit 1
fi

mkdir -p "$out_dir"
keytool -genkeypair -v \
  -keystore "$out_dir/upload-keystore.jks" \
  -storetype JKS \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias "$alias_name" \
  -storepass "$store_password" \
  -keypass "$key_password" \
  -dname "$dname"

# base64 is what the workflow decodes from the KEYSTORE_BASE64 secret. `-w0`
# keeps it on one line (GNU coreutils); macOS needs `base64 -i file`.
if base64 --help 2>&1 | grep -q -- '-w'; then
  base64 -w0 "$out_dir/upload-keystore.jks" > "$out_dir/keystore.base64"
else
  base64 -i "$out_dir/upload-keystore.jks" | tr -d '\n' > "$out_dir/keystore.base64"
fi

cat <<EOF
Keystore written to $out_dir/upload-keystore.jks

Add these GitHub Actions secrets (Settings → Secrets and variables → Actions):
  KEYSTORE_BASE64   the contents of $out_dir/keystore.base64
  KEYSTORE_PASSWORD $store_password
  KEY_ALIAS         $alias_name
  KEY_PASSWORD      <the key password you set>

Then copy the keystore somewhere offline and delete $out_dir.
EOF
