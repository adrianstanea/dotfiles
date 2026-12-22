{{- /*
  Shared helpers for chezmoi scripts; include after `set -euo pipefail`:
    {{ template "lib.sh" . }}
  Every script that includes this re-runs when it changes, so keep it small and stable.
*/ -}}

export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"

log() { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }
die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}
has() { command -v "$1" >/dev/null 2>&1; }
need() { has "$1" || die "$1 is required${2:+: $2}"; }

# Run a command as root: directly when root, else with sudo.
as_root() {
  if ((EUID == 0)); then
    "$@"
  else
    sudo "$@"
  fi
}

# retry <attempts> <command...>: back off 2s, 4s, ... between attempts.
retry() {
  local attempts=$1 i
  shift
  for ((i = 1; i <= attempts; i++)); do
    "$@" && return 0
    ((i < attempts)) && sleep $((i * 2))
  done
  return 1
}
