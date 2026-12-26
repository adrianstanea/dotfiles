# Tutorial 5: Work in a project with zellij, Neovim and yazi

In this tutorial you set up a workspace for one project and practise the whole loop: edit, run, browse, commit, walk away and come back. Do each step yourself. You need the `cliTools` feature and [Tutorial 2](02-tour-of-the-shell.md).

## Who does what

| Tool | Its job | How you reach it |
| --- | --- | --- |
| **zellij** | Holds the workspace: panes, tabs, and a session that outlives the terminal window | `zellij` |
| **Neovim** | Edits code; language servers, tests and debugging | a pane, `nvim` |
| **yazi** | Looks around and moves files | `<leader>-` in Neovim, `y` in a shell |

One project is one zellij **session**. Inside it, keep one long-running Neovim and put everything else in the panes and tabs around it.

## The keys, in one picture

Three rules cover navigation:

1. **Ctrl-h/j/k/l moves.** Left, down, up, right, whether the neighbour is a Neovim split or a zellij pane. At the left or right edge it goes on to the next tab.
2. **Ctrl-Space, then a letter, manages zellij.** `p` panes, `t` tabs, `r` resize, `m` move, `s` scroll, `o` session.
3. **Space manages Neovim.** It is the leader key, as before.

zellij starts **locked**: every other Ctrl key goes straight to the program in the pane, so Ctrl-o, Ctrl-r, Ctrl-s and Ctrl-t do what you expect in Neovim and the shell. The bar at the bottom shows which mode you are in and what each letter does. **Esc** or **Enter** locks again.

## 1. Start a session

```bash
cd ~/dotfiles
zellij -s dotfiles -n dev
```

`-s` names the session and `-n dev` uses the layout in `~/.config/zellij/layouts/dev.kdl`: a tab `code` with Neovim above a shell, a tab `git` with lazygit, and a tab `shell`.

The first time, a floating window asks whether the `vim-navigator` plugin may read the running command and write to the terminal. Press **y**. zellij remembers the answer. The plugin needs both to tell whether a pane runs Neovim and to pass the key on to it.

## 2. Move around

You start in Neovim.

1. Press **Ctrl-j**. You are in the shell below.
2. Press **Ctrl-k**. You are back in Neovim.
3. In Neovim, type `:vsplit`. Press **Ctrl-l** and **Ctrl-h** to move between the two splits.
4. Press **Ctrl-l** again from the right split. There is no pane further right, so you land in the `git` tab. **Ctrl-h** brings you back.

To jump to a tab by number, press **Ctrl-Space**, `t`, then `1`, `2` or `3`.

## 3. Open files with yazi, from Neovim

In Neovim, press **Space** then `-`. yazi opens in a floating window on the current file.

- `h j k l` moves, `.` shows hidden files, `/` finds in the folder, `z` jumps with fzf, `Z` with zoxide.
- **Enter** opens the file in the Neovim you are already in.
- **Ctrl-v** opens it in a vertical split, **Ctrl-x** in a horizontal one.
- `r` renames. Open buffers follow, and the language server is told.
- `a` creates a file, or a folder if the name ends in `/`.
- **Ctrl-s** searches the text in this folder, `q` closes.

The other ways in are still there: `<leader>ff` to find a file by name, `<leader>fw` to search contents, and `<leader>a` then `<leader>1` to pin a file with harpoon and jump back to it.

## 4. Browse from the shell

Go to the shell pane (**Ctrl-j**) and type:

```bash
y
```

Walk into `docs`, then press `q`. The shell is now in that folder. Press `Q` instead when you want to quit and stay where you were.

Use this to move around and to look at things. To edit, go back to the Neovim pane and open the file from there.

!!! warning "Keep Neovim in its own pane"
    The plugin recognises Neovim only when it is the command the pane is running. A Neovim started **by** another program (by yazi when you press Enter in the shell, by `git commit`, by a script) is not recognised: Ctrl-h/j/k/l then moves between zellij panes. Inside such an editor use `Ctrl-w` then `h/j/k/l` for splits. It is fine for a quick edit, which you close with `:q`.

## 5. Run things next to the code

In the shell pane, run your tests or a watcher. Then:

- **Alt-f** shows a floating shell over everything, for one-off commands. **Alt-f** hides it; it keeps running.
- **Alt-n** opens another pane.
- **Ctrl-Space**, `p`, `f` makes the focused pane fill the screen. The same keys undo it.
- **Ctrl-Space**, `r`, then `h j k l` resizes. **Esc** when done.
- **Ctrl-Space**, `p`, `x` closes the pane.

To read back through output, press **Ctrl-Space**, `s`. Move with `j k`, `d` and `u`. Press `e` to open the whole scrollback in Neovim, where you can search and copy with the keys you know.

## 6. Commit

Press **Ctrl-Space**, `t`, `2` for lazygit: Space stages, `c` commits, `P` pushes. Inside Neovim, `<leader>gg` opens the same thing in a floating terminal, and `<leader>gs` stages the hunk under the cursor.

## 7. Walk away and come back

Press **Ctrl-Space**, `o`, `d` to detach. Everything keeps running. Close the terminal if you like.

```bash
zellij ls                 # sessions
zellij attach dotfiles    # back where you were
```

Closing the terminal window also detaches. **Ctrl-Space**, `o`, `w` lists sessions and switches between them, one per project. **Ctrl-Space** then **Ctrl-q** quits.

## What changes in a shell pane

Ctrl-h/j/k/l belong to navigation, so in a pane that is not running Neovim:

| You used | Use instead |
| --- | --- |
| Ctrl-l (clear the screen) | `clear` |
| Ctrl-k (delete to end of line) | Ctrl-u deletes the whole line |
| Ctrl-j / Ctrl-k in fzf or atuin | Ctrl-n / Ctrl-p or the arrows |
| Ctrl-j for a newline in Claude Code | Type `\` and then Enter |

Over SSH the pane runs `ssh`, not Neovim, so a remote Neovim does not receive these keys either; use `Ctrl-w` there.

## Recap

| You want to | Press |
| --- | --- |
| Move to another split, pane or tab | Ctrl-h/j/k/l |
| Open a file | `<leader>-` or `<leader>ff` |
| Change the shell's directory visually | `y`, then `q` |
| Run a quick command | Alt-f |
| Read old output | Ctrl-Space `s`, then `e` |
| Jump to a tab | Ctrl-Space `t` and its number |
| Leave and return | Ctrl-Space `o` `d`, then `zellij attach` |

More keys: the [cheat sheet](../reference/keybindings-and-aliases.md) and [Neovim](../reference/neovim.md).
