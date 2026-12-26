#!/usr/bin/env bats
# git-commit-policy: message checks and sign-off.

setup() {
  # Git hooks in a linked worktree export GIT_DIR; never touch that repository.
  # shellcheck disable=SC2046
  unset $(git rev-parse --local-env-vars)
  policy="$BATS_TEST_DIRNAME/../../home/dot_local/bin/executable_git-commit-policy"
  repo="$BATS_TEST_TMPDIR/repo"
  git init -q "$repo"
  cd "$repo" || return
  git config user.name "Test User"
  git config user.email "test@example.com"
}

check() { printf '%s\n' "$@" | bash "$policy" check-text; }

@test "accepts a well-formed signed message" {
  run check "fix(zsh): Load local.zsh first" "" "Signed-off-by: Test User <test@example.com>"
  [ "$status" -eq 0 ]
}

@test "rejects Co-authored-by trailers" {
  run check "fix(zsh): Load it" "" "Co-authored-by: A <a@b.c>" "Signed-off-by: Test User <test@example.com>"
  [ "$status" -eq 1 ]
  [[ $output == *"Co-authored-by trailers are forbidden"* ]]
}

@test "rejects a subject without a type" {
  run check "Load local.zsh" "" "Signed-off-by: Test User <test@example.com>"
  [ "$status" -eq 1 ]
  [[ $output == *"type(scope): Summary"* ]]
}

@test "rejects a non-imperative summary and missing sign-off" {
  run check "fix(zsh): Fixed loading"
  [ "$status" -eq 1 ]
  [[ $output == *"imperative mood"* ]]
  [[ $output == *"Signed-off-by"* ]]
}

@test "rejects body lines over 72 characters" {
  run check "docs: Explain it" "" "$(printf 'x%.0s' {1..73})" "" "Signed-off-by: Test User <test@example.com>"
  [ "$status" -eq 1 ]
  [[ $output == *"exceeds 72 characters"* ]]
}

@test "skips format checks when the repository opts out, keeps the co-author ban" {
  git config commitPolicy.format false
  run check "whatever I like"
  [ "$status" -eq 0 ]
  run check "whatever" "" "Co-authored-by: A <a@b.c>"
  [ "$status" -eq 1 ]
}

@test "sign adds the committer's Signed-off-by once" {
  printf 'fix(zsh): Load it\n' >msg
  bash "$policy" sign msg
  bash "$policy" sign msg
  [ "$(grep -c '^Signed-off-by: Test User <test@example.com>$' msg)" -eq 1 ]
}
