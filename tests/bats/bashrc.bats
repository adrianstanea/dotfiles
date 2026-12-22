#!/usr/bin/env bats
# modify_dot_bashrc: keeps the dotfiles blocks current, leaves the rest alone.

setup() {
  root="$BATS_TEST_DIRNAME/../.."
  tmpl="$root/home/modify_dot_bashrc"
  export HOME="$BATS_TEST_TMPDIR/home"
  mkdir -p "$HOME"
}

# render <fixture> < input: print the new ~/.bashrc for that fixture's config.
render() {
  chezmoi execute-template --with-stdin \
    --source "$root/home" \
    --config "$root/tests/fixtures/$1.toml" --config-format toml \
    --cache "$BATS_TEST_TMPDIR/cache" \
    --persistent-state "$BATS_TEST_TMPDIR/state.boltdb" \
    --file "$tmpl"
}

@test "an empty file gets only the tool paths block" {
  run render workstation-wsl </dev/null
  [ "$status" -eq 0 ]
  [[ ${lines[0]} == "# >>> dotfiles: tool paths >>>" ]]
  [[ $output != *"switch to zsh"* ]]
}

@test "user content is kept and the result is stable" {
  printf 'alias ll="ls -l"\n\n\n' >"$BATS_TEST_TMPDIR/in"
  render workstation-wsl <"$BATS_TEST_TMPDIR/in" >"$BATS_TEST_TMPDIR/once"
  render workstation-wsl <"$BATS_TEST_TMPDIR/once" >"$BATS_TEST_TMPDIR/twice"
  [ "$(sed -n 1p "$BATS_TEST_TMPDIR/once")" = 'alias ll="ls -l"' ]
  [ -z "$(sed -n 2p "$BATS_TEST_TMPDIR/once")" ]
  [ "$(sed -n 3p "$BATS_TEST_TMPDIR/once")" = "# >>> dotfiles: tool paths >>>" ]
  cmp "$BATS_TEST_TMPDIR/once" "$BATS_TEST_TMPDIR/twice"
}

@test "containers also switch to zsh, replacing an older copy of the block" {
  printf '%s\n' 'export A=1' '' \
    '# >>> dotfiles: switch to zsh in containers >>>' 'old' \
    '# <<< dotfiles: switch to zsh in containers <<<' 'export B=2' >"$BATS_TEST_TMPDIR/in"
  run render container <"$BATS_TEST_TMPDIR/in"
  [ "$status" -eq 0 ]
  [[ $output == *"export A=1"*"export B=2"*"tool paths"*"exec zsh"* ]]
  [[ $output != *old* ]]
  [ "$(grep -c '>>> dotfiles: switch to zsh' <<<"$output")" -eq 1 ]
}

@test "the result is valid bash that puts the shims on PATH" {
  render container </dev/null >"$BATS_TEST_TMPDIR/bashrc"
  run env -i HOME="$HOME" PATH=/usr/bin:/bin bash -c ". '$BATS_TEST_TMPDIR/bashrc'; echo \"\$PATH\""
  [ "$status" -eq 0 ]
  [[ $output == "$HOME/.local/bin:$HOME/.local/share/mise/shims:/usr/bin:/bin" ]]
}
