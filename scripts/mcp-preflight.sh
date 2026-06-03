#!/usr/bin/env bash

set -euo pipefail

fail() {
  echo "FAIL: $1"
  exit "${2:-1}"
}

append_unique() {
  local value="$1"
  local item
  [[ -n "$value" ]] || return 0

  for item in "${CANDIDATES[@]}"; do
    [[ "$item" == "$value" ]] && return 0
  done

  CANDIDATES+=("$value")
}

build_candidates() {
  local value

  # Explicit override comes first.
  append_unique "${CHROME_DEBUG_HOST:-}"

  # CLI arg wins over auto-discovery when provided.
  append_unique "${1:-}"

  # Docker Desktop often maps this name to the host.
  if getent hosts host.docker.internal >/dev/null 2>&1; then
    append_unique "host.docker.internal"
  fi

  # In many container setups this is the local gateway.
  value="$(ip route | awk '/default/ { print $3; exit }')"
  append_unique "$value"

  # On WSL2/container hybrids the resolver gateway is sometimes the reachable host hop.
  value="$(awk '/^nameserver/ { print $2; exit }' /etc/resolv.conf)"
  append_unique "$value"
}

probe_target() {
  local target="$1"
  local base_url="http://${target}:9222"

  if curl -fsS --max-time 3 "${base_url}/json/version" -o "$VERSION_JSON"; then
    TARGET="$target"
    BASE_URL="$base_url"
    return 0
  fi

  return 1
}

TARGET=""
BASE_URL=""
declare -a CANDIDATES=()
build_candidates "${1:-}"

[[ ${#CANDIDATES[@]} -gt 0 ]] || fail "Could not determine any host candidate target." 10

VERSION_JSON="$(mktemp)"
LIST_JSON="$(mktemp)"
trap 'rm -f "$VERSION_JSON" "$LIST_JSON"' EXIT

echo "Info: Probing Chrome DevTools candidates on port 9222"
for candidate in "${CANDIDATES[@]}"; do
  echo "Info: Trying ${candidate}"
  if probe_target "$candidate"; then
    break
  fi
done

if [[ -z "$TARGET" ]]; then
  echo "Info: Candidates tested: ${CANDIDATES[*]}"
  echo "Info: This usually means host routing differs from the container assumptions."
  echo "Info: If using Windows + WSL2 + devcontainers, start Chrome with:"
  echo "Info:   --remote-debugging-port=9222 --remote-debugging-address=0.0.0.0 --user-data-dir=%TEMP%\\chrome-profile-mcp"
  echo "Info: Then find the reachable host IP and rerun: ./scripts/mcp-preflight.sh <host-ip>"
  fail "Cannot reach any Chrome DevTools endpoint on port 9222 from this container." 20
fi

echo "Info: Selected target: ${TARGET}"
echo "Info: Probing ${BASE_URL}/json/version"

python3 - "$VERSION_JSON" <<'PY'
import json
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)

browser = data.get("Browser")
ws = data.get("webSocketDebuggerUrl")

if not browser:
    print("FAIL: /json/version did not include Browser field")
    sys.exit(21)

if not ws:
    print("FAIL: /json/version did not include webSocketDebuggerUrl")
    sys.exit(22)

print(f"Info: Browser: {browser}")
print(f"Info: webSocketDebuggerUrl: {ws}")
PY

echo "Info: Probing ${BASE_URL}/json/list"
if ! curl -fsS --max-time 3 "${BASE_URL}/json/list" -o "$LIST_JSON"; then
  fail "Connected to /json/version, but /json/list is not reachable." 23
fi

python3 - "$LIST_JSON" <<'PY'
import json
import sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    data = json.load(f)

if not isinstance(data, list):
    print("FAIL: /json/list did not return an array")
    sys.exit(24)

print(f"Info: DevTools targets visible: {len(data)}")
PY

echo
echo "PASS: Chrome DevTools remote debugging is reachable from this devcontainer."
echo "PASS: Use MCP browser URL: ${BASE_URL}"