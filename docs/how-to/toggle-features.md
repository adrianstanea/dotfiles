# Turn features on or off

Optional parts of the setup are controlled by feature flags. Your machine's **profile** sets their defaults, and an entry in your chezmoi config overrides one. The full list with the defaults per profile is in [Feature flags](../reference/configuration.md#feature-flags).

## Change a flag

1. Open the config:

   ```bash
   chezmoi edit-config        # opens ~/.config/chezmoi/chezmoi.toml
   ```

2. Add or edit the value under `[data.features]`. Delete a line to go back to the profile's default:

   ```toml
   [data.features]
   texlive = true
   ```

3. Preview and apply:

   ```bash
   chezmoi diff
   chezmoi apply
   ```

## Change the profile

Set `profile` under `[data]` to `workstation`, `container` or `minimal`, then `chezmoi apply`. Flags listed under `[data.features]` keep their values; delete them to take the new profile's defaults.

## Answer the questions again

To be asked the profile and opt-in questions again, use the interactive init:

```bash
chezmoi --source ~/git-repos/adrianstanea/dotfiles init
```

Questions are only asked for flags that are missing from your config. To be asked about one flag again, delete its line from `chezmoi.toml` first.

## What turning a feature off does

Turning a flag off **stops future installs**. It never uninstalls anything:

| Feature | To remove it by hand |
| --- | --- |
| `cliTools`, `fastfetch`, `copilotCli` | `rm ~/.config/mise/conf.d/<set>.toml` (chezmoi leaves an ignored file in place), then `mise prune`. Without fastfetch the greeting disappears by itself |
| `gitSource` | `sudo rm /usr/local/bin/git` and the rest of the `/usr/local` install |
| `ghostty` | `systemctl --user disable app-com.mitchellh.ghostty.service`, then `sudo pacman -R ghostty` |
| `cfs` | Run the uninstaller in `~/analog/cfs/<version>`, or delete that directory |
| `texlive` | `sudo rm -rf /usr/local/texlive/<year>` |

## Override a value for one run

To try a flag without saving it, set the value from the command line:

```bash
chezmoi apply --override-data '{"features":{"fastfetch":false}}'
```
