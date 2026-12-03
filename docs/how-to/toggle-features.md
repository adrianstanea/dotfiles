# Turn features on or off

Optional parts of the setup are controlled by feature flags in your machine's chezmoi config. The full list with defaults is in [Feature flags](../reference/configuration.md#feature-flags).

## Change a flag

1. Open the config:

   ```bash
   chezmoi edit-config        # opens ~/.config/chezmoi/chezmoi.toml
   ```

2. Edit the value under `[data.features]`:

   ```toml
   [data.features]
   texlive = true
   ```

3. Preview and apply:

   ```bash
   chezmoi diff
   chezmoi apply
   ```

## Answer the questions again

To be asked every feature question again, use the interactive init:

```bash
chezmoi --source ~/git-repos/adrianstanea/dotfiles init
```

Questions are only asked for flags that are missing from your config. To be asked about one flag again, delete its line from `chezmoi.toml` first.

## What turning a feature off does

Turning a flag off **stops future installs**. It never uninstalls anything:

| Feature | To remove it by hand |
| --- | --- |
| `cliTools` | `rm -rf ~/.local/share/mise ~/.local/bin/mise` |
| `fastfetch` | `rm ~/.local/bin/fastfetch` (the greeting disappears by itself) |
| `copilotCli` | `rm ~/.local/bin/copilot` |
| `gitSource` | `sudo rm /usr/local/bin/git` and the rest of the `/usr/local` install |
| `ghostty`, `zsh`, `unzip` | `sudo pacman -R <package>` |
| `ghosttyService` | `systemctl --user disable app-com.mitchellh.ghostty.service` |
| `cfs` | Run the uninstaller in `~/analog/cfs/<version>`, or delete that directory |
| `texlive` | `sudo rm -rf /usr/local/texlive/<year>` |

## Override a value for one run

To try a flag without saving it, set the value from the command line:

```bash
chezmoi apply --override-data '{"features":{"fastfetch":false}}'
```
