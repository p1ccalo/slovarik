#!/usr/bin/env bash
# Take a screenshot of the iPhone screen into ./screenshots/.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

UDID="${UDID:-$(xtool devices 2>/dev/null | awk '/\[usb\]/{print $NF; exit}')}"
if [[ -z "${UDID:-}" ]]; then
  echo "✗ iPhone не найден по USB." >&2
  exit 1
fi

mkdir -p screenshots
OUT="screenshots/iphone-$(date +%Y%m%d-%H%M%S).png"
pm3 developer dvt screenshot --udid "$UDID" "$OUT"
echo "✓ $OUT"
