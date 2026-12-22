#!/usr/bin/env bash
# Some dev container images create ~/.local and ~/.config as root, which breaks every
# user-level installer (uv tools, mise, chezmoi externals). Reclaim them once, before the
# other scripts run; a no-op when the user already owns them.
set -euo pipefail

user="$(id -u):$(id -g)"
for dir in "$HOME/.local" "$HOME/.config"; do
  [[ -e $dir ]] || continue
  if [[ -n $(find "$dir" ! -uid "$(id -u)" -print -quit 2>/dev/null) ]]; then
    echo "Reclaiming $dir for $(id -un) (it contains files owned by another user)."
    sudo chown -R "$user" "$dir"
  fi
done
