# Modern CLI toolset installed by mise (~/.config/mise/conf.d/cli-tools.toml).
# Sourced after Oh My Zsh so these key bindings and aliases win.
# Every block is skipped when its tool is missing.

# mise: per-directory tool versions (node, ...). Shims in 10-paths.zsh cover
# non-interactive shells; activate gives interactive shells exact versions.
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi

# zoxide: `z <part-of-path>` jumps, `zi` picks interactively.
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# atuin owns Ctrl-R (replacing fzf's history widget); Up arrow stays normal.
if (( $+commands[atuin] )); then
  eval "$(atuin init zsh --disable-up-arrow)"
fi

if (( $+commands[eza] )); then
  alias ls='eza --group-directories-first'
  alias ll='eza -l --git --group-directories-first'
  alias la='eza -la --git --group-directories-first'
  alias lt='eza --tree --level=2 --group-directories-first'
fi

if (( $+commands[bat] )); then
  export BAT_THEME=${BAT_THEME:-ansi}
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
  export MANROFFOPT=-c
fi

# fzf: use fd for file/dir lists (respects .gitignore, shows dotfiles).
if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
  export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
  export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
fi
if (( $+commands[bat] )); then
  export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
fi

# yazi: `y` opens the file manager and cds to where you quit.
if (( $+commands[yazi] )); then
  y() {
    local tmp cwd
    tmp=$(mktemp -t yazi-cwd.XXXXXX)
    yazi "$@" --cwd-file="$tmp"
    cwd=$(<"$tmp")
    [[ -n $cwd && $cwd != "$PWD" ]] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
fi

# starship last, so it wraps the final prompt setup.
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi
