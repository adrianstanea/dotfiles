# Keybindings and aliases cheat sheet

Editor keys are in the [Neovim cheat sheet](neovim.md#cheat-sheet).

## Shell keys

| Key | Action | From |
| --- | --- | --- |
| Ctrl-R | Search all history (Ctrl-R again cycles global / host / session / directory) | atuin |
| Up arrow | Previous command, filtered to the current directory | atuin, zsh |
| Ctrl-T | Insert file path(s) picked with fzf, with a bat preview | fzf + fd |
| Alt-C | `cd` into a directory picked with fzf | fzf + fd |
| Tab | Completion menu in fzf | fzf-tab |
| → or End | Accept the grey autosuggestion | zsh-autosuggestions |
| Esc Esc | Add or remove `sudo` on the current or previous command | OMZ `sudo` |
| Ctrl-Z | On an empty prompt, resume the suspended job (for example nvim) | OMZ `fancy-ctrl-z` |
| Space then Tab after `z foo` | Pick among zoxide's matches | zoxide |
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

## zoxide

zoxide ranks the directories you have visited; it only jumps to ones already in its database.

| Command | Does |
| --- | --- |
| `z foo` | Jump to the best match for `foo` |
| `z foo bar` | Match both words, in order; the last one must be in the final path component |
| `z foo /` | Jump into a subdirectory whose name starts with `foo` |
| `z ..`, `z path/`, `z -` | Behaves like `cd` |
| `zi foo` | Pick a match with fzf |
| `zoxide query -ls` | List the database with scores |
| `zoxide add <dir>` / `zoxide remove <dir>` | Add or forget a directory |
| `zoxide import atuin --merge` | Seed the database from atuin history |

See [configuring zoxide](cli-tools.md#configuring-zoxide) for the options.

## forgit

fzf pickers over Git. Run them as `git forgit <command>`; the short forgit aliases are off, so `ga`, `gd` and `gco` are the plain Git aliases.

| Command | Picks |
| --- | --- |
| `git forgit add` | Files to stage |
| `git forgit diff` | Changed files to view |
| `git forgit log` | Commits to browse |
| `git forgit reset_head` | Files to unstage |
| `git forgit checkout_file` | Files whose changes to **discard** |
| `git forgit switch_branch` | A branch to switch to |
| `git forgit stash_show` / `stash_push` | A stash to view / files to stash |
| `git forgit rebase` / `fixup` | A commit to rebase from / to fix up |
| `git forgit clean` | Untracked files to **delete** |

In the picker: Tab selects, `?` toggles the preview, Enter confirms, Esc cancels. The [forgit README](https://github.com/wfxr/forgit#-features) lists every command.

## Other shell helpers

- **you-should-use** prints a reminder when an alias exists for the command you typed. `export YSU_MODE=ALL` shows every match; `export YSU_MESSAGE_POSITION=after` moves the reminder below the output.

Oh My Zsh's [git plugin](https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git) adds about 150 aliases. The most useful are `gst` (status), `gco` (checkout), `gcb` (checkout -b), `ga`/`gaa` (add), `gcmsg` (commit -m), `gp`/`gl` (push/pull), `glog` and `grbi` (rebase -i). Run `alias | grep git` for all of them.

## Git aliases

| Command | Does |
| --- | --- |
| `git dft` | Working-tree diff with difftastic (structural) |
| `git dlog` | `git log -p` with difftastic |

## In the tools

**atuin** (Ctrl-R): type to filter, Enter or Tab to put the command on the prompt, Ctrl-R to change the filter, Esc to close.

**lazygit**: Space stage, `c` commit, `P` push, `p` pull, `b` branches, `r` rebase menu on a commit, `z` undo, `?` help, `q` quit.

**yazi**: `h j k l` or arrows to move, Enter to open, Space to select, `y` / `x` / `p` to yank / cut / paste, `d` trash, `a` create, `r` rename, `/` find, `z` jump with fzf, `Z` with zoxide, `~` help, `q` quit. Inside Neovim it opens with `<leader>-` ([Neovim keys](neovim.md#files-yazi)).

**zellij** starts locked, so Ctrl keys reach the program in the pane. Always active:

| Keys | Action |
| --- | --- |
| Ctrl-h/j/k/l | Move between panes and Neovim splits; left and right go on to the next tab |
| Alt-n / Alt-f | New pane / show or hide floating panes |
| Alt-h/j/k/l | Move between panes, even out of Neovim |
| Ctrl-Space | Unlock |

After Ctrl-Space: `p` panes (`n` new, `d` / `r` split down / right, `x` close, `f` fullscreen), `t` tabs (`n` new, number to jump, `r` rename), `r` resize, `m` move, `s` scroll (`e` opens it in Neovim, `f` searches), `o` session (`d` detach, `w` switch), Ctrl-q quit. Esc locks again. Config: `dot_config/zellij/`; [tutorial](../tutorials/05-work-in-zellij-yazi-nvim.md).

**btop**: `m` menu, `f` filter processes, `k` kill, `q` quit. Settings changed in the menu are not saved: the config is tracked. To keep a change, edit `home/dot_config/btop/btop.conf` and apply.

**cmus**: `5` browse files, `a` add to the library, `2` library, Enter play, `c` pause, `b` / `z` next / previous, `q` quit.

**mpv**: Space pause, arrows seek, `9` / `0` volume, `f` fullscreen, `q` quit.

**Okular**: Space or PgDn forward, Ctrl-G go to page, Ctrl-Home / Ctrl-End start / end, Alt-Shift-Left / Right back / forward, Ctrl-F find (F3 / Shift-F3 next / previous), Ctrl-+ / Ctrl-- zoom, F6 annotations, Ctrl-Shift-P presentation (Esc leaves). With LaTeX, Shift-click in the Browse tool (Ctrl-1) jumps to the source once an editor is set under Settings → Configure Okular → Editor.

**Gwenview**: Space / Backspace next / previous image, `F` toggle zoom to fit, Ctrl-Shift-F full screen, Esc back to Browse mode, Ctrl-R / Ctrl-Shift-R rotate right / left, Shift-C crop, Shift-R resize, Ctrl-S save, Del trash, F2 rename, F4 sidebar.

**Obsidian**: Ctrl-P command palette (lists each command's hotkey), Ctrl-O quick switcher (Shift-Enter creates the note), Ctrl-Shift-F search all notes, Ctrl-E toggle editing / reading view, `[[` link to a note. Change keys under Settings → Hotkeys.

**delta** (in the pager): `n` / `N` next / previous file, `/` search, `q` quit.
