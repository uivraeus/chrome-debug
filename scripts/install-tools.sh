#!/usr/bin/env bash
set -euo pipefail

# APT packages
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  ca-certificates \
  curl \
  jq \
  unzip

# Chrome for Testing
case "$(dpkg --print-architecture)" in
  amd64) platform=linux64 ;;
  arm64) platform=linux-arm64 ;;
  *)
    echo "Chrome for Testing does not support architecture: $(dpkg --print-architecture)" >&2
    exit 1
    ;;
esac

if ! url="$(curl -fsSL --max-time 30 \
  https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json |
  jq -er --arg platform "$platform" \
    '.channels.Stable.downloads.chrome[] | select(.platform == $platform) | .url | select(type == "string" and length > 0)')"; then
  echo "Could not find a Chrome for Testing download URL for $platform." >&2
  exit 1
fi

curl -fsSL "$url" -o /tmp/chrome-for-testing.zip
sudo unzip -q /tmp/chrome-for-testing.zip -d /opt 
sudo mv "/opt/chrome-$platform" /opt/chrome-for-testing
rm /tmp/chrome-for-testing.zip

# Chrome's archive specifies its version-dependent APT dependencies.
sudo DEBIAN_FRONTEND=noninteractive apt-get satisfy -y --no-install-recommends \
  "$(sudo paste -sd, /opt/chrome-for-testing/deb.deps)"

# Fail early if Chrome cannot start
/opt/chrome-for-testing/chrome --version

# Claude in the devcontainer
if ! command -v claude >/dev/null 2>&1; then
  curl -fsSL https://claude.ai/install.sh | bash
fi
