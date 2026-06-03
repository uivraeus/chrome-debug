#!/usr/bin/env bash

set -euo pipefail

fail() {
  echo "FAIL: $1"
  exit "${2:-1}"
}

choose_target() {
  if getent hosts host.docker.internal >/dev/null 2>&1; then
    echo "host.docker.internal"
    return 0
  fi

  ip route | awk '/default/ { print $3; exit }'
}

TARGET="${1:-}"
if [[ -z "$TARGET" ]]; then
  TARGET="$(choose_target)"
fi

[[ -n "$TARGET" ]] || fail "Could not determine host target (host.docker.internal or default gateway)." 10

BASE_URL="http://${TARGET}:9222"
VERSION_JSON="$(mktemp)"
LIST_JSON="$(mktemp)"
trap 'rm -f "$VERSION_JSON" "$LIST_JSON"' EXIT

echo "Info: Selected target: ${TARGET}"
echo "Info: Probing ${BASE_URL}/json/version"

if ! curl -fsS --max-time 3 "${BASE_URL}/json/version" -o "$VERSION_JSON"; then
  fail "Cannot reach ${BASE_URL}. Start Chrome on the host with --remote-debugging-port=9222 and retry." 20
fi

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