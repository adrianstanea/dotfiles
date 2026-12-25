#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
images=(
  ubuntu:24.04
  debian:12
  archlinux:latest
  mcr.microsoft.com/devcontainers/base:ubuntu-24.04
)

if [[ ${1:-} == --all ]]; then
  for image in "${images[@]}"; do
    "$0" "$image"
  done
  exit 0
fi

image=${1:?usage: tests/container/run.sh IMAGE | --all}
supported=false
for candidate in "${images[@]}"; do
  if [[ $image == "$candidate" ]]; then
    supported=true
    break
  fi
done
if [[ $supported != true ]]; then
  echo "unsupported integration image: $image" >&2
  exit 2
fi

docker pull "$image"
docker_args=(--rm --init --user 0:0)
if [[ -n ${TEST_CA_DIR:-} ]]; then
  ca_dir=$(cd -- "$TEST_CA_DIR" && pwd -P)
  docker_args+=(
    --mount "type=bind,source=$ca_dir,target=/tmp/dotfiles-test-ca,readonly"
    --env DOTFILES_TEST_CA_DIR=/tmp/dotfiles-test-ca
  )
fi

# Authenticated GitHub API calls avoid the anonymous rate limit. Passing only the
# name keeps the value off the command line.
if [[ -n ${GITHUB_TOKEN:-} ]]; then
  docker_args+=(--env GITHUB_TOKEN)
fi

docker run "${docker_args[@]}" \
  --mount "type=bind,source=$repo_root,target=/dotfiles,readonly" \
  --entrypoint bash "$image" -euc '
set -euo pipefail
export HOME=/root
export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"
export DOTFILES_TEST_SKIP_EXTERNAL_SKILLS=true

install_test_ca() {
  shopt -s nullglob
  ca_files=("$DOTFILES_TEST_CA_DIR"/*.crt)
  if ((${#ca_files[@]} == 0)); then
    echo "TEST_CA_DIR contains no .crt files" >&2
    exit 1
  fi
  if command -v update-ca-certificates >/dev/null 2>&1; then
    install -d /usr/local/share/ca-certificates/dotfiles-test
    install -m 644 "${ca_files[@]}" /usr/local/share/ca-certificates/dotfiles-test/
    update-ca-certificates
  elif command -v update-ca-trust >/dev/null 2>&1; then
    install -d /etc/ca-certificates/trust-source/anchors
    install -m 644 "${ca_files[@]}" /etc/ca-certificates/trust-source/anchors/
    update-ca-trust extract
  else
    echo "container has no supported CA trust updater" >&2
    exit 1
  fi
  export SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt
}

if command -v apt-get >/dev/null 2>&1; then
  apt-get update
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    ca-certificates curl git gpg libatomic1 tar
  if [[ -n ${DOTFILES_TEST_CA_DIR:-} ]]; then
    install_test_ca
  fi
elif command -v pacman >/dev/null 2>&1; then
  if [[ -n ${DOTFILES_TEST_CA_DIR:-} ]]; then
    install_test_ca
  fi
  sed -i -e "/^NoProgressBar\$/d" -e "/^\[options\]/a DisableDownloadTimeout" \
    /etc/pacman.conf
  pacman -Sy --noconfirm archlinux-keyring
  pacman -Syu --noconfirm --needed ca-certificates curl gcc-libs git gnupg tar
else
  echo "unsupported container package manager" >&2
  exit 1
fi

mkdir -p "$HOME/.config/chezmoi"
cat >"$HOME/.config/chezmoi/chezmoi.toml" <<EOF
[data]
profile = "container"
githubDefault = ""
EOF

test_root=$(mktemp -d /tmp/dotfiles-test.XXXXXX)
cp -R /dotfiles "$test_root/dotfiles"
cd "$test_root/dotfiles"
./install
chezmoi apply --verbose
chezmoi verify

provision_log=$(mktemp "$test_root/provision.XXXXXX")
if ! mise run provision 2>&1 | tee "$provision_log"; then
  rm -f "$provision_log"
  exit 1
fi
if ! grep -Eq "changed=0([[:space:]]|$)" "$provision_log"; then
  rm -f "$provision_log"
  echo "Ansible did not report an unchanged second run." >&2
  exit 1
fi
rm -f "$provision_log"

for command in chezmoi mise gh zsh; do
  command -v "$command" >/dev/null || {
    echo "expected command not installed: $command" >&2
    exit 1
  }
done
'
