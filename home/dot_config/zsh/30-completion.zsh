# Register custom completions before initializing completion.

if [[ -d $HOME/.zfunc ]]; then
  fpath=($HOME/.zfunc $fpath)
fi

autoload -Uz compinit
compinit

if (( $+commands[uv] )); then
  eval "$(uv generate-shell-completion zsh)"
fi
if (( $+commands[uvx] )); then
  eval "$(uvx --generate-shell-completion zsh)"
fi
