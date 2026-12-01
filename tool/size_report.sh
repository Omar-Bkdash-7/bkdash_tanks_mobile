#!/usr/bin/env bash
# Writes a size table for the built APKs, and appends it to the CI step summary.
#
#   bash tool/size_report.sh size-report.md
#
# It is the CI counterpart of docs/platform/docs/perf/baseline.md: the baseline is measured by
# hand once, this table is what every later pull request can compare against.
set -euo pipefail

out=${1:-size-report.md}

{
  printf '| Artefact | Bytes | MiB |\n'
  printf '|---|---:|---:|\n'
  shopt -s nullglob
  found=0
  for apk in apps/*/build/app/outputs/flutter-apk/*.apk; do
    bytes=$(wc -c <"$apk" | tr -d ' ')
    mib=$(awk -v b="$bytes" 'BEGIN { printf "%.1f", b / 1048576 }')
    printf '| `%s` | %s | %s |\n' "$apk" "$bytes" "$mib"
    found=$((found + 1))
  done
  if [ "$found" -eq 0 ]; then
    printf '| (no APK found — build one flavor first) | 0 | 0.0 |\n'
  fi
} >"$out"

cat "$out"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  cat "$out" >>"$GITHUB_STEP_SUMMARY"
fi
