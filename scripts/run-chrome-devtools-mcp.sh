#!/usr/bin/env bash

set -euo pipefail

append_unique() {
  local value="$1"
  local item
  [[ -n "$value" ]] || return 0

  for item in "${CANDIDATES[@]}"; do
    [[ "$item" == "$value" ]] && return 0
  done

  CANDIDATES+=("$value")
}

select_reachable_target() {
  local candidate
  local base_url

  for candidate in "${CANDIDATES[@]}"; do
    base_url="http://${candidate}:9222"
    if curl -fsS --max-time 2 "${base_url}/json/version" >/dev/null; then
      echo "$candidate"
      return 0
    fi
  done

  return 1
}

declare -a CANDIDATES=()
append_unique "${CHROME_DEBUG_HOST:-}"

if getent hosts host.docker.internal >/dev/null 2>&1; then
  append_unique "host.docker.internal"
fi

append_unique "$(ip route | awk '/default/ { print $3; exit }')"
append_unique "$(awk '/^nameserver/ { print $2; exit }' /etc/resolv.conf)"

TARGET="$(select_reachable_target || true)"
if [[ -z "$TARGET" ]]; then
  echo "Could not find reachable Chrome DevTools endpoint on port 9222." >&2
  echo "Run ./scripts/mcp-preflight.sh for diagnostics or set CHROME_DEBUG_HOST explicitly." >&2
  exit 10
fi

BROWSER_URL="http://${TARGET}:9222"

exec npx -y chrome-devtools-mcp@latest \
  --browser-url="${BROWSER_URL}" \
  --experimentalPageIdRouting \
  --isolated