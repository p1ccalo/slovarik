#!/usr/bin/env bash
# Build the app, install it on the connected iPhone, and launch it.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

UDID="${UDID:-$(xtool devices 2>/dev/null | awk '/\[usb\]/{print $NF; exit}')}"
if [[ -z "${UDID:-}" ]]; then
  echo "✗ iPhone не найден по USB." >&2
  echo "  Подключи кабель, разблокируй телефон и проверь: xtool devices" >&2
  exit 1
fi

echo "▶ Устройство: $UDID"
xtool dev run --udid "$UDID" --usb

exec "$(dirname "${BASH_SOURCE[0]}")/launch.sh"
