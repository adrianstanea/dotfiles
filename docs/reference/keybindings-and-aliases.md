# Keybindings and aliases cheat sheet

## Shell keys

| Key | Action | From |
| --- | --- | --- |
| Ctrl-R | Search all history (Ctrl-R again cycles global / host / session / directory) | atuin |
| Up arrow | Previous command, filtered to the current directory | atuin, zsh |
| Ctrl-T | Insert file path(s) picked with fzf, with a bat preview | fzf + fd |
| Alt-C | `cd` into a directory picked with fzf | fzf + fd |
| Tab | Completion menu in fzf | fzf-tab |
| → or End | Accept the grey autosuggestion | zsh-autosuggestions |
| Ctrl-W / Alt-B / Alt-F | Delete word back / word back / word forward | zsh (emacs mode) |

## Aliases and functions

| Command | Does | Defined in |
| --- | --- | --- |
| `ls` | `eza --group-directories-first` | `45-cli-tools.zsh` |
| `ll` | Long listing with a git status column | `45-cli-tools.zsh` |
| `la` | `ll` including dotfiles | `45-cli-tools.zsh` |
| `lt` | Tree, two levels | `45-cli-tools.zsh` |
| `z <part>` / `zi` / `z -` | Jump by frecency / pick interactively / go back | zoxide |
| `y` | yazi; cd to the directory you quit in | `45-cli-tools.zsh` |
| `vim`, `vi` | `nvim` | `40-tools.zsh` |
| `gh-whoami` | Which GitHub account and identity apply here, and why | `60-github.zsh` |
| `gh-accounts-login` | Log in every configured account gh doesn't know yet | `60-github.zsh` |
| `git-clone-sub <url> <dir>... [--branch b]` | Clone only some directories, with history rewritten to them | `40-tools.zsh` |
| `ros2-env`, `zephyr-env`, `cfs-env`, `maxim-env` | Activate an SDK in this shell | `50-environments.zsh` |
| `rm -r ...` | Guarded: refuses protected paths and unsaved Git work; `RM_GUARD=off` to bypass | `~/.local/bin/rm` |
| `sec-scan [--quick] [dir]` | Run every security scanner over a project | `~/.local/bin` |
| `wsl-cleanup` | Reclaim disk space (dry run by default) | `~/.local/bin` |
| `adi-usb-attach` | Attach the ADI debug probes (`cfs.debugProbes`) to WSL with usbipd (`features.cfs`) | `~/.local/bin` |

Oh My Zsh's [git plugin](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git) adds about 150 aliases. The most useful are `gst` (status), `gco` (checkout), `gcb` (checkout -b), `ga`/`gaa` (add), `gcmsg` (commit -m), `gp`/`gl` (push/pull), `glog` and `grbi` (rebase -i). Run `alias | grep git` for all of them.

## Git aliases

| Command | Does |
| --- | --- |
| `git dft` | Working-tree diff with difftastic (structural) |
| `git dlog` | `git log -p` with difftastic |

## In the tools

**atuin** (Ctrl-R): type to filter, Enter or Tab to put the command on the prompt, Ctrl-R to change the filter, Esc to close.

**lazygit**: Space stage, `c` commit, `P` push, `p` pull, `b` branches, `r` rebase menu on a commit, `z` undo, `?` help, `q` quit.

**yazi**: `h j k l` or arrows to move, Enter to open, Space to select, `y` / `x` / `p` to yank / cut / paste, `d` trash, `a` create, `r` rename, `/` find, `z` jump with zoxide, `~` help, `q` quit.

**zellij**: Ctrl-p pane mode (`n` new, `x` close, arrows to move), Ctrl-t tab mode, Ctrl-n resize, Ctrl-s scroll/search, Ctrl-o session (`d` detach), Ctrl-q quit. The status bar always shows the current mode's keys.

**btop**: `m` menu, `f` filter processes, `k` kill, `q` quit.

**delta** (in the pager): `n` / `N` next / previous file, `/` search, `q` quit.
