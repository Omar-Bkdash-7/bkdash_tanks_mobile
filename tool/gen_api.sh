#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
exec dart run tool/gen_api.dart "$@"
