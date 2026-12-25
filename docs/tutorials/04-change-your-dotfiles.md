# Tutorial 4: Change your dotfiles safely

In this tutorial you make a small, real change to the dotfiles: a new shell alias. You go through the full loop: edit the source, preview, apply, test and commit. You will use this loop for every change.

## The one idea to remember

The files in your home directory (`~/.zshrc`, `~/.config/...`) are **generated**. The **source** is this repository, under `home/`. Always edit the source and let chezmoi write the target; edits made directly in `~` get overwritten. More detail in [How chezmoi manages this repository](../explanation/chezmoi-model.md).

## 1. Find the source file

The alias belongs with the other CLI-tool settings, in `~/.config/zsh/45-cli-tools.zsh`. Ask chezmoi where its source is:

```bash
chezmoi source-path ~/.config/zsh/45-cli-tools.zsh
```

```text
/home/you/git-repos/adrianstanea/dotfiles/home/dot_config/zsh/45-cli-tools.zsh
```

The `dot_` prefix becomes a leading `.` in the target. See the [repository layout](../reference/repository-layout.md) for the other prefixes.

## 2. Edit it

Open the source file (`chezmoi edit ~/.config/zsh/45-cli-tools.zsh` does the same thing) and add this inside the eza block:

```zsh
  alias l1='eza -1 --group-directories-first'
```

## 3. Preview the change

```bash
chezmoi diff
```

You see exactly what will change in `~`. Nothing has been written yet. If the diff shows other, unexpected changes, stop and read [Troubleshooting](../how-to/troubleshooting.md#chezmoi-wants-to-overwrite-a-file-i-changed).

## 4. Apply it

```bash
chezmoi apply ~/.config/zsh/45-cli-tools.zsh   # just this file
# or: chezmoi apply                             # everything
```

## 5. Test it

Open a new terminal, or reload the shell in place:

```bash
exec zsh
l1
```

## 6. Commit it

```bash
cd ~/git-repos/adrianstanea/dotfiles
git add home/dot_config/zsh/45-cli-tools.zsh
git commit -m "feat(zsh): Add l1 alias for one-per-line listings"
```

Before the commit goes in, the hooks scan the change for secrets and check the message against the [commit policy](../how-to/write-commit-messages.md): `type(scope): Summary`, no `Co-authored-by`, and a `Signed-off-by` that is added for you.

## 7. Update the docs

Aliases are listed in the [cheat sheet](../reference/keybindings-and-aliases.md). Add `l1` there in the same commit (`git commit --amend`), so the reference stays true.

## Variations you will meet

| Change | Do this |
| --- | --- |
| A tool or package list | Edit `home/.chezmoidata/*.yaml` or a mise config in `home/dot_config/mise/`; `chezmoi apply` re-runs the matching installer |
| A templated file (`*.tmpl`) | Preview the rendered output with `chezmoi cat ~/target`, then diff and apply |
| A feature on or off | `chezmoi edit-config`, then apply. See [Choose a profile and compose features](../how-to/toggle-features.md) |
| Something only for this machine | Use the untracked local files instead. See [machine-local settings](../how-to/machine-local-settings.md) |

You now know the whole workflow. The [how-to guides](../README.md#how-to-guides) build on it.
