#!/usr/bin/env bats
# rm guard: refuses recursive removal of protected paths and unrecoverable Git work.

setup() {
  # Git hooks in a linked worktree export GIT_DIR; never touch that repository.
  # shellcheck disable=SC2046
  unset $(git rev-parse --local-env-vars)
  guard="$BATS_TEST_DIRNAME/../../home/dot_local/bin/executable_rm"
  export HOME="$BATS_TEST_TMPDIR/home"
  mkdir -p "$HOME/git-repos/acct" "$HOME/scratch"
  unset RM_GUARD RM_GUARD_PROTECT
  export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@e.x \
    GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@e.x
}

new_repo() {
  git init -q "$1"
  git -C "$1" commit -q --allow-empty -m init
}

@test "non-recursive removal passes through" {
  touch "$HOME/scratch/f"
  run bash "$guard" "$HOME/scratch/f"
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/scratch/f" ]
}

@test "refuses HOME and git-repos account directories" {
  run bash "$guard" -rf "$HOME"
  [ "$status" -eq 1 ]
  [[ $output == *"protected path"* ]]
  run bash "$guard" -rf "$HOME/git-repos/acct"
  [ "$status" -eq 1 ]
}

@test "refuses a repository with uncommitted files" {
  new_repo "$HOME/scratch/r"
  touch "$HOME/scratch/r/new"
  run bash "$guard" -r "$HOME/scratch/r"
  [ "$status" -eq 1 ]
  [[ $output == *"uncommitted or untracked"* ]]
}

@test "refuses a directory holding a nested repository without a remote" {
  new_repo "$HOME/scratch/outer/r"
  run bash "$guard" -rf "$HOME/scratch/outer"
  [ "$status" -eq 1 ]
  [[ $output == *"has no remote"* ]]
}

@test "removes plain directories" {
  mkdir -p "$HOME/scratch/plain/sub"
  run bash "$guard" -rf "$HOME/scratch/plain"
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/scratch/plain" ]
}

@test "RM_GUARD=off bypasses the checks" {
  new_repo "$HOME/scratch/r2"
  RM_GUARD=off run bash "$guard" -rf "$HOME/scratch/r2"
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/scratch/r2" ]
}

@test "extra protected paths from RM_GUARD_PROTECT" {
  mkdir -p "$HOME/keep"
  # shellcheck disable=SC2088 # the guard expands a literal ~ itself
  RM_GUARD_PROTECT="~/keep" run bash "$guard" -rf "$HOME/keep"
  [ "$status" -eq 1 ]
}
