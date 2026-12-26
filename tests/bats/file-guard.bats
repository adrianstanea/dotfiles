#!/usr/bin/env bats
# git-file-guard: machine-wide file checks on staged changes.

setup() {
  # Git hooks in a linked worktree export GIT_DIR; never touch that repository.
  # shellcheck disable=SC2046
  unset $(git rev-parse --local-env-vars)
  guard="$BATS_TEST_DIRNAME/../../home/dot_local/bin/executable_git-file-guard"
  export XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config"
  export PREK_HOME="$BATS_TEST_TMPDIR/prek"
  mkdir -p "$XDG_CONFIG_HOME/prek"
  cp "$BATS_TEST_DIRNAME/../../home/dot_config/prek/global-hooks.toml" "$XDG_CONFIG_HOME/prek/"
  export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
  git init -q "$BATS_TEST_TMPDIR/repo"
  cd "$BATS_TEST_TMPDIR/repo" || return
}

add_large_file() {
  head -c 2000000 /dev/urandom >big.bin
  git add big.bin
}

@test "passes a clean commit silently" {
  echo hello >a.txt
  git add a.txt
  run bash "$guard"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "blocks a large file and says how to skip" {
  add_large_file
  run bash "$guard"
  [ "$status" -eq 1 ]
  [[ $output == *"big.bin"* ]]
  [[ $output == *"SKIP_FILE_GUARD=1"* ]]
}

@test "blocks a private key" {
  printf -- '-----BEGIN %s KEY-----\n' "RSA PRIVATE" >key
  git add key
  run bash "$guard"
  [ "$status" -eq 1 ]
  [[ $output == *"detect-private-key"* ]]
}

@test "SKIP_FILE_GUARD skips the checks" {
  add_large_file
  SKIP_FILE_GUARD=1 run bash "$guard"
  [ "$status" -eq 0 ]
}

@test "does nothing without the global hook list" {
  add_large_file
  rm "$XDG_CONFIG_HOME/prek/global-hooks.toml"
  run bash "$guard"
  [ "$status" -eq 0 ]
}
