#!/usr/bin/env bash
set -euo pipefail

# Pixi (package and environment manager): https://pixi.prefix.dev/
# Installs into ~/.pixi. Upgrade later with `pixi self-update`.

if command -v pixi >/dev/null 2>&1 || [[ -x "$HOME/.pixi/bin/pixi" ]]; then
  echo "pixi already installed; upgrade with: pixi self-update"
  exit 0
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "curl is required to install pixi." >&2
  exit 1
fi

echo "Installing pixi..."
curl -fsSL https://pixi.sh/install.sh |
  PIXI_HOME="$HOME/.pixi" PIXI_NO_PATH_UPDATE=1 DO_NOT_TRACK=1 sh
