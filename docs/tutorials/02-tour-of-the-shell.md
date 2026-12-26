# Tutorial 2: A tour of the shell

This tutorial walks you through the tools you will use every day, one small exercise at a time. Do each step yourself; muscle memory is the point. You need a terminal from [Tutorial 1](01-set-up-a-new-machine.md).

## 1. Read the prompt

Open a terminal in a Git repository:

```bash
cd ~/dotfiles
```

The starship prompt shows the directory, the branch and, when relevant, the Git status, the Python virtualenv, the Node version and how long the last command took:

```text
~/dotfiles main [!?]
❯
```

`!` means modified files and `?` untracked files. Run `sleep 3` and watch `took 3s` appear. The prompt turns red after a failed command: try `false`.

## 2. List files with eza

```bash
ls        # eza, directories first
ll        # long listing with a git status column
la        # like ll, including dotfiles
lt        # tree, two levels deep
```

In `ll`, the git column shows `M` (modified), `N` (new) and `-` (unchanged) for each file.

## 3. Jump around with zoxide

zoxide remembers the directories you visit and ranks them by how often and how recently you use them ("frecency").

```bash
cd ~/dotfiles/home/dot_config/zsh
cd ~
z zsh          # jumps back to .../dot_config/zsh
z dot          # jumps to the best match for "dot"
zi             # pick from all known directories with fzf
z -            # back to the previous directory
```

Keep using plain `cd` for new places; `z` gets better as it learns.

## 4. Search your history with atuin

Press **Ctrl-R**. atuin opens a full-screen search over your entire shell history, stored in a local SQLite database:

- Type part of a command to filter.
- Press **Ctrl-R** again to cycle the filter: global → host → session → directory.
- **Enter** puts the command on your prompt so you can edit it first; **Tab** does the same.
- **Esc** closes it.

Try it: type `zoxide` after Ctrl-R. The **Up arrow** still walks plain history in the current session, filtered to the current directory.

## 5. Find files: fd, fzf and bat

```bash
fd zsh             # files whose name matches "zsh", respecting .gitignore
fd -e toml         # by extension
```

Now press **Ctrl-T** at an empty prompt. fzf lists files (via fd) with a **bat preview** on the right. Pick one and its path is pasted into the command line. Type `bat ` first and then press Ctrl-T to view the picked file with syntax highlighting.

Other fzf keys:

- **Alt-C**: fuzzy-pick a directory and `cd` into it.
- **Tab** while completing (`cd ~/do<Tab>`): fzf-tab shows completions in fzf.

Search file **contents** with ripgrep:

```bash
rg zsh_add_path    # every line that uses zsh_add_path
```

## 6. Accept suggestions

As you type, zsh-autosuggestions shows a grey completion from your history. Press **→** (Right arrow) or **End** to accept it.

## 7. Browse with yazi

```bash
y
```

yazi opens in the current directory. Move with the arrow keys or `h j k l`, preview files on the right, and press `q` to quit. Because you started it with `y`, your shell **cds to the directory you quit in**. Press `F1` or `~` inside yazi for its key help.

## 8. Get quick help

```bash
tldr tar           # short examples
man git-log        # full manual, coloured by bat
```

## 9. Look at the system

```bash
btop               # CPU, memory, disks, processes; q to quit
lazydocker         # containers, logs and stats (needs Docker running)
```

## 10. Split the terminal (optional)

`tmux` and `zellij` are both installed. zellij shows its keys at the bottom of the screen, so it is the easier one to learn:

```bash
zellij
```

Press **Alt-n** for a new pane and **Ctrl-h/j/k/l** to move between panes. Press **Ctrl-Space**, `t`, `n` for a new tab and **Ctrl-Space**, `o`, `d` to detach; `zellij attach` brings you back. [Tutorial 5](05-work-in-zellij-yazi-nvim.md) builds a whole workflow on this.

## Recap

| You want to | Use |
| --- | --- |
| Go somewhere you've been | `z part` or `zi` |
| Repeat an old command | Ctrl-R |
| Insert a file path | Ctrl-T |
| Search file contents | `rg pattern` |
| Browse visually | `y` |
| Remember how a command works | `tldr cmd` |

Keep the [cheat sheet](../reference/keybindings-and-aliases.md) nearby. **Next:** [Everyday Git](03-everyday-git.md).
