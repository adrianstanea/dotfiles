# Tool completions. Oh My Zsh already ran compinit; run it here only without it.

if (( ! $+functions[compdef] )); then
  autoload -Uz compinit
  compinit
fi

if (( $+commands[uv] )); then
  eval "$(uv generate-shell-completion zsh)"
fi
if (( $+commands[uvx] )); then
  eval "$(uvx --generate-shell-completion zsh)"
fi
