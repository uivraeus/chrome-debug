#!/usr/bin/env bash

set -euxo pipefail

# Named volumes (e.g. .claude) are created owned by root, so fix ownership
# of the whole home dir to make them writable by the current user
sudo chown -R "$(id -u):$(id -g)" "$HOME"

# Invoke other setup/config scripts
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

$SCRIPT_DIR/../scripts/install-tools.sh
