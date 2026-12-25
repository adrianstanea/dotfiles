# Oh My Zsh and its plugins.

export ZSH=${ZSH:-$HOME/.oh-my-zsh}
# chezmoi owns $ZSH (pinned in .chezmoidata/tools.yaml): no self-update, and the
# cache lives outside it so chezmoi's exact checkout stays clean.
zstyle ':omz:update' mode disabled
export ZSH_CACHE_DIR=${ZSH_CACHE_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/oh-my-zsh}
# starship (45-cli-tools.zsh) draws the prompt when installed.
if (( $+commands[starship] )); then
  ZSH_THEME=""
else
  ZSH_THEME=${ZSH_THEME:-robbyrussell}
fi

# The git plugin keeps the short aliases; forgit is used as `git forgit <command>`.
export FORGIT_NO_ALIASES=1

# Order matters: fzf-tab loads before the plugins that wrap widgets, and
# zsh-syntax-highlighting loads last.
plugins=(
  git
  sudo
  fancy-ctrl-z
  fzf
  fzf-tab
  fzf-zsh-plugin
  forgit
  you-should-use
  zsh-autosuggestions
  zsh-syntax-highlighting
)

# Custom completions must be on fpath before Oh My Zsh runs compinit.
[[ -d $HOME/.zfunc ]] && fpath=($HOME/.zfunc $fpath)

if [[ -r $ZSH/oh-my-zsh.sh ]]; then
  source "$ZSH/oh-my-zsh.sh"
else
  print "zsh: Oh My Zsh was not found at $ZSH" >&2
fi

# `git forgit` needs the plugin's bin directory on PATH.
[[ -n ${FORGIT_INSTALL_DIR:-} ]] && zsh_add_path "$FORGIT_INSTALL_DIR/bin"
