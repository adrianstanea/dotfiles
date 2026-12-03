# System-info greeting (fastfetch) for new top-level terminals only.
# Opt out with DOTFILES_NO_GREETING=1 (e.g. in 90-local.zsh) or ~/.hushlogin.

zsh_show_greeting() {
  [[ -o interactive && -t 1 ]] || return 0
  (( $+commands[fastfetch] )) || return 0
  (( ${SHLVL:-1} <= 1 )) || return 0
  [[ -z ${DOTFILES_NO_GREETING:-} && ! -e $HOME/.hushlogin ]] || return 0
  [[ -z ${TMUX:-} && -z ${STY:-} && -z ${ZELLIJ:-} && -z ${INSIDE_EMACS:-} ]] || return 0
  [[ ${TERM_PROGRAM:-} != vscode ]] || return 0
  [[ -z ${CLAUDECODE:-} && -z ${SSH_ORIGINAL_COMMAND:-} ]] || return 0
  fastfetch
}

zsh_show_greeting
unfunction zsh_show_greeting
