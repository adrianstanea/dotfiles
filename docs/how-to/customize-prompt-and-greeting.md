# Customize the prompt and the greeting

## Change the prompt (starship)

Edit `home/dot_config/starship.toml`, then `chezmoi apply` and open a new terminal. The current config shows the directory, Git branch and status, Python and Node versions, the container name, and the duration of commands that take over 2 s. It uses plain-text symbols because no Nerd Font is assumed.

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

Edit `home/dot_config/fastfetch/config.jsonc`. Add or remove entries in `modules`; `fastfetch --list-modules` lists them all. Test without applying:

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
| Everywhere | `features.fastfetch = false` (see [Turn features on or off](toggle-features.md)) and delete `~/.config/mise/conf.d/fastfetch.toml` |

The greeting only appears in top-level interactive terminals. It is already skipped in nested shells, tmux, screen, zellij, VS Code, Emacs, Claude Code and anything that is not a TTY.
