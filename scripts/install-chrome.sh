#!/usr/bin/env bash
set -euo pipefail

case "$(dpkg --print-architecture)" in
  amd64) platform=linux64 ;;
  arm64) platform=linux-arm64 ;;
  *)
    echo "Chrome for Testing does not support architecture: $(dpkg --print-architecture)" >&2
    exit 1
    ;;
esac

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  ca-certificates curl python3 unzip

url="$(python3 - "$platform" <<'PY'
import json
import sys
import urllib.request

with urllib.request.urlopen(
    "https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json",
    timeout=30,
) as response:
    downloads = json.load(response)["channels"]["Stable"]["downloads"]["chrome"]

print(next(item["url"] for item in downloads if item["platform"] == sys.argv[1]))
PY
)"

curl -fsSL "$url" -o /tmp/chrome-for-testing.zip
unzip -q /tmp/chrome-for-testing.zip -d /opt
mv "/opt/chrome-$platform" /opt/chrome-for-testing
rm /tmp/chrome-for-testing.zip

DEBIAN_FRONTEND=noninteractive apt-get satisfy -y --no-install-recommends \
  "$(paste -sd, /opt/chrome-for-testing/deb.deps)"

/opt/chrome-for-testing/chrome --version
