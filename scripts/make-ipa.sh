#!/usr/bin/env bash
# Build a signed .ipa (for cloud device farms, TestFlight-style checks, sharing).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

xtool dev build --ipa --sign "$@"
cp -f xtool/hello_ios.ipa ./hello_ios.ipa
echo "✓ ./hello_ios.ipa готов ($(du -h ./hello_ios.ipa | cut -f1))"
