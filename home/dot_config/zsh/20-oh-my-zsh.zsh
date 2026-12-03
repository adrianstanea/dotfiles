# Oh My Zsh and its plugins.

export ZSH=${ZSH:-$HOME/.oh-my-zsh}
# starship (45-cli-tools.zsh) draws the prompt when installed.
if (( $+commands[starship] )); then
  ZSH_THEME=""
else
  ZSH_THEME=${ZSH_THEME:-robbyrussell}
fi

plugins=(
  git
  zsh-syntax-highlighting
  zsh-autosuggestions
  fzf
  fzf-tab
  fzf-zsh-plugin
)

if [[ -r $ZSH/oh-my-zsh.sh ]]; then
  source "$ZSH/oh-my-zsh.sh"
else
  print "zsh: Oh My Zsh was not found at $ZSH" >&2
fi
