# General executable and documentation paths.

zsh_add_path \
  "$HOME/bin" \
  "${MISE_DATA_DIR:-$HOME/.local/share/mise}/shims" \
  "$HOME/.local/bin" \
  "$HOME/.pixi/bin" \
  /usr/local/bin \
  /usr/local/texlive/2025/bin/x86_64-linux \
  "$HOME/.local/texlive/2026/bin/x86_64-linux"

# Later entries take priority. The 2025 path is for machines with the older system-wide install.
for texlive_dir in /usr/local/texlive/2025 "$HOME/.local/texlive/2026"; do
  if [[ -d $texlive_dir ]]; then
    export MANPATH="$texlive_dir/texmf-dist/doc/man:${MANPATH#:}"
    export INFOPATH="$texlive_dir/texmf-dist/doc/info:${INFOPATH#:}"
  fi
done
unset texlive_dir

# Throwaway directories stay out of zoxide. Setting this replaces the default, so keep $HOME.
export _ZO_EXCLUDE_DIRS="$HOME:/tmp/*:*/.worktrees/*"
