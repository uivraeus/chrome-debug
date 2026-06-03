#!/usr/bin/env bash

set -euo pipefail

choose_target() {
  if getent hosts host.docker.internal >/dev/null 2>&1; then
    echo "host.docker.internal"
    return 0
  fi

  ip route | awk '/default/ { print $3; exit }'
}

TARGET="${CHROME_DEBUG_HOST:-}"
if [[ -z "$TARGET" ]]; then
  TARGET="$(choose_target)"
fi

if [[ -z "$TARGET" ]]; then
  echo "Could not determine host target. Set CHROME_DEBUG_HOST explicitly." >&2
  exit 10
fi

BROWSER_URL="http://${TARGET}:9222"

exec npx -y chrome-devtools-mcp@latest \
  --browser-url="${BROWSER_URL}" \
  --experimentalPageIdRouting \
  --isolated