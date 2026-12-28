#!/usr/bin/env bash
# Launch the already-installed app on the connected iPhone.
# (xtool launch is broken on iOS 17+, so we use pymobiledevice3 / pm3.)
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

UDID="${UDID:-$(xtool devices 2>/dev/null | awk '/\[usb\]/{print $NF; exit}')}"
if [[ -z "${UDID:-}" ]]; then
  echo "✗ iPhone не найден по USB." >&2
  exit 1
fi

# Bundle ID from xtool.yml (e.g. com.example.hello-ios)
BUNDLE_ID="$(grep -E '^bundleID:' xtool.yml | sed -E 's/^bundleID:[[:space:]]*//; s/["'"'"']//g' | tr -d '[:space:]')"
if [[ -z "$BUNDLE_ID" ]]; then
  echo "✗ Не смог прочитать bundleID из xtool.yml" >&2
  exit 1
fi

# On the device xtool installs the app with an "XTL-<TEAM_ID>." prefix.
ACTUAL_ID="$(pm3 apps list 2>/dev/null | python3 -c '
import json, sys
bid = sys.argv[1]
try:
    data = json.load(sys.stdin)
except Exception:
    print(bid); sys.exit(0)
for k in data:
    if k == bid or k.endswith("." + bid):
        print(k); break
else:
    print(bid)
' "$BUNDLE_ID")"

echo "▶ Запуск $ACTUAL_ID (разблокируй телефон, если он заблокирован)"
if ! PM3_OUT="$(pm3 developer dvt launch "$ACTUAL_ID" 2>&1)"; then
  echo "$PM3_OUT" >&2
  echo "✗ Не удалось запустить. Частые причины:" >&2
  echo "  • телефон заблокирован — разблокируй экран и повтори" >&2
  echo "  • приложение ещё не установлено — запусти ./scripts/deploy.sh" >&2
  exit 1
fi
echo "$PM3_OUT" | tail -1
