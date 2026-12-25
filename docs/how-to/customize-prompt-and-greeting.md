# Customize the prompt and the greeting

## Change the prompt (starship)

Edit `home/dot_config/starship.toml`, then `chezmoi apply` and open a new terminal. The current config uses plain-text symbols because no Nerd Font is assumed. Its `format` line lists modules explicitly, so a module appears only when its `$name` is in that line.

| Shows | When |
| --- | --- |
| User and host | SSH and similar sessions |
| Directory, Git branch, state and status | Always / in a repository |
| `py`, `node`, `rs`, `cmake` versions | In a project of that kind |
| `direnv <loaded>/<allowed>` | In a directory with an `.envrc` |
| `[name]` | In a container |
| `took 5s` | After a command longer than 2 s |
| `jobs 1` | A job is suspended or in the background (`fg`, or Ctrl-Z on an empty prompt) |
| `x1` | The last command failed, with its exit code |

Git status symbols: `+` staged, `!` modified, `?` untracked, `✘` deleted, `»` renamed, `=` conflicted, `$` stashed, `⇡` ahead, `⇣` behind, `⇕` diverged.

`starship explain` describes the current prompt and `starship timings` shows which modules are slow. To try another style without changing the config:

```bash
starship preset pure-preset > /tmp/p.toml
STARSHIP_CONFIG=/tmp/p.toml zsh   # exit to go back
```

Common changes:

```toml
add_newline = true                 # blank line between prompts

[directory]
truncation_length = 2              # shorter paths

[cmd_duration]
min_time = 500                     # show durations from 0.5 s
```

Browse ready-made styles with `starship preset --list`, then `starship preset <name> > /tmp/p.toml` to try one. Every module is documented at <https://starship.rs/config/>.

### Use icons

Install a [Nerd Font](https://www.nerdfonts.com) and select it in your terminal (Windows Terminal → Profile → Appearance). Then start from `starship preset nerd-font-symbols`. Set `gui.nerdFontsVersion: "3"` in `home/dot_config/lazygit/config.yml` too.

### Go back to the Oh My Zsh theme

Remove `starship` from `home/dot_config/mise/conf.d/cli-tools.toml` and run `mise prune`. `20-oh-my-zsh.zsh` falls back to robbyrussell when starship is missing. For a different Oh My Zsh theme, set `ZSH_THEME=...` in `~/.config/zsh/local.zsh`.

## Change the greeting (fastfetch)

Edit `home/dot_config/fastfetch/config.jsonc`. The greeting groups facts into system, hardware and session sections, with bars for memory, swap and disk. Add or remove entries in `modules`; `fastfetch --list-modules` lists them all. Test without applying:

```bash
fastfetch --config ~/git-repos/adrianstanea/dotfiles/home/dot_config/fastfetch/config.jsonc
```

Change the logo:

```jsonc
"logo": { "type": "small" }        // or "source": "arch", or "type": "none"
```

### Turn the greeting off

| Scope | Do this |
| --- | --- |
| This machine | `touch ~/.hushlogin`, or `export DOTFILES_NO_GREETING=1` in `~/.config/zsh/90-local.zsh` |
| Everywhere | `features.fastfetch = false` (see [Choose a profile and compose features](toggle-features.md)) and delete `~/.config/mise/conf.d/fastfetch.toml` |

The greeting only appears in top-level interactive terminals. It is already skipped in nested shells, tmux, screen, zellij, VS Code, Emacs, Claude Code and anything that is not a TTY.
