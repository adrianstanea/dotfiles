# How the shell starts up

## Small numbered files

`~/.zshrc` is a three-line loop that sources `~/.config/zsh/*.zsh` in name order. Each file owns one concern: options, paths, the framework, completion, tools, environments, GitHub and the greeting. The two-digit prefixes make the order explicit and leave gaps for new files: `45-cli-tools.zsh` slotted in between `40` and `50` without renumbering anything. Reading or changing one concern means opening one file.

The order matters in a few places:

- **Helpers first** (`00`): `zsh_add_path` and `zsh_source_if_file` are used by everything after.
- **PATH before tools** (`10`): later files test `$+commands[tool]`, which only works once `PATH` is set.
- **Framework before overrides** (`20` → `45`): Oh My Zsh's fzf plugin binds Ctrl-R. atuin, loaded later in `45`, rebinds it. starship initializes last so it wraps the final prompt.
- **Local overrides late** (`90`, `local.zsh`): machine-specific settings beat shared ones.
- **Greeting last-ish** (`95`): it can read switches set by `90-local.zsh`.

## Every tool block is guarded

Each integration is wrapped in `if (( $+commands[tool] ))`. A machine where a tool failed to install, or a feature is off, gets a working shell with that one piece missing, never an error at startup. This is also why the gitconfig uses delta only when it is on `PATH`.

## Interactive vs non-interactive shells

`~/.zshrc` is read only by **interactive** shells. Scripts, `zsh -c` and many GUI-launched programs get the environment they inherit and nothing more. Two mechanisms cover the tools for both cases:

- **`mise activate`** (interactive): a precmd hook puts the exact tool versions for the current directory on `PATH`, so `cd` into a project with `mise.toml` switches versions immediately.
- **mise shims** (`~/.local/share/mise/shims` in `10-paths.zsh`): small executables that resolve the right version at call time. Programs started from your shell inherit this `PATH`, so they see the tools too.

nvm used to be lazy-loaded through wrapper functions, which only existed in interactive shells and cost time on first use. mise replaces both the wrappers and that delay.

## What startup costs

Measured on the reference WSL2 machine with `hyperfine -N 'zsh -i -c exit'`, the total is about 1.1 s:

| Stage | Approx. |
| --- | --- |
| Oh My Zsh and its plugins (`20`) | 480 ms |
| `compinit` and uv completions (`30`) | 300 ms |
| All CLI tool hooks (`45`) | 70 ms (mise 33, atuin 17, starship 10, others < 5) |
| fastfetch (only in real terminals) | 15 ms |

The framework, not the tools, dominates. The usual next steps are: cache `compinit` (`compinit -C` with a daily rebuild), generate the uv completions once into `~/.zfunc` instead of running `uv generate-shell-completion` on every start, and drop Oh My Zsh plugins you don't use.

## Why the greeting is so picky

A banner is nice in a new window and noise everywhere else: nested shells, multiplexer panes, IDE terminals, AI-agent shells and anything that captures output. `95-greeting.zsh` therefore checks for a real top-level TTY and a list of known embedding environments, and stays silent otherwise.
