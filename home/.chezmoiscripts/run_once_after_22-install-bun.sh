#!/usr/bin/env bash
set -euo pipefail

bun_home="$HOME/.bun"

if [[ -x "$bun_home/bin/bun" ]]; then
  echo "bun already installed at $bun_home."
  exit 0
fi

if ! command -v unzip >/dev/null 2>&1; then
  if [[ "$(uname -s)" != "Linux" ]]; then
    echo "Bun's installer requires unzip; install it and run chezmoi again." >&2
    exit 1
  fi

  sudo_cmd=()
  if ((EUID != 0)); then
    if ! command -v sudo >/dev/null 2>&1; then
      echo "Bun's installer requires unzip, and sudo is unavailable to install it." >&2
      exit 1
    fi
    sudo_cmd=(sudo)
  fi

  echo "Installing unzip (required by Bun)..."
  if command -v apt-get >/dev/null 2>&1; then
    "${sudo_cmd[@]}" apt-get update
    "${sudo_cmd[@]}" apt-get install -y --no-install-recommends unzip
  elif command -v dnf >/dev/null 2>&1; then
    "${sudo_cmd[@]}" dnf install -y unzip
  elif command -v pacman >/dev/null 2>&1; then
    "${sudo_cmd[@]}" pacman -S --needed --noconfirm unzip
  elif command -v zypper >/dev/null 2>&1; then
    "${sudo_cmd[@]}" zypper --non-interactive install unzip
  elif command -v apk >/dev/null 2>&1; then
    "${sudo_cmd[@]}" apk add unzip
  else
    echo "No supported package manager found; install unzip and run chezmoi again." >&2
    exit 1
  fi

  if ! command -v unzip >/dev/null 2>&1; then
    echo "unzip installation completed without providing the unzip command." >&2
    exit 1
  fi
fi

echo "Installing bun..."
curl -fsSL https://bun.sh/install | bash
