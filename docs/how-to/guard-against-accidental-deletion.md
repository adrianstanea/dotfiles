# Guard against accidental deletion

`~/.local/bin/rm` is a thin wrapper around the real `rm` (`features.rmGuard`, default on). It comes before `/usr/bin/rm` on `PATH`, so it protects interactive shells, scripts **and AI agents** started from your shell. Non-recursive calls pass straight through. On `rm -r` / `-R` / `--recursive` it refuses to:

1. remove a **protected path, or any directory that contains one**: `/`, `~`, `~/git-repos`, every account directory directly under it (`~/git-repos/adrianstanea`, …), `~/.ssh`, `~/.gnupg` and `~/.config/gh`;
2. destroy **Git work that can't be restored**:
   - a repository with uncommitted or untracked files, stashes, unpushed commits or no remote;
   - a directory inside a repository that holds uncommitted or untracked files;
   - a directory with such a repository nested up to three levels deep.

Ignored files never block, so `rm -rf build node_modules .venv` keeps working. A clean, fully pushed clone can still be deleted, because it can be cloned again.

```text
$ rm -rf ~/git-repos/adrianstanea
rm guard: refusing to remove /home/you/git-repos/adrianstanea: protected path (/home/you/git-repos/adrianstanea)
rm guard: bypass deliberately with RM_GUARD=off rm ... (or /usr/bin/rm)

$ rm -rf src
rm guard: refusing to remove src: it contains uncommitted or untracked files of /home/you/git-repos/adrianstanea/dotfiles
```

zsh also pauses for 10 seconds before confirming `rm *` (`setopt RM_STAR_WAIT` in `00-options.zsh`).

## Delete something the guard refuses

First make sure you really mean it (`git status`, `git log --branches --not --remotes`, `git stash list`). Then:

```bash
RM_GUARD=off rm -rf path        # one command
/usr/bin/rm -rf path            # same, calling the real rm
```

## Protect more paths

Add a colon-separated list in `~/.config/zsh/90-local.zsh` (or any environment your tools inherit):

```zsh
export RM_GUARD_PROTECT="$HOME/analog:$HOME/MaximSDK:/mnt/data"
```

To protect a path on every machine, add it to the `protected=(...)` line in `home/dot_local/bin/executable_rm`.

## Limits

- `sudo rm` uses root's `PATH` (`secure_path`) and **bypasses the guard**.
- Programs that call `/usr/bin/rm` by absolute path, or delete through system calls (Python's `shutil.rmtree`, `find -delete`, file managers), bypass it too.
- Non-recursive `rm file` is not checked. A modified tracked file can be restored only if you committed it. Commit early.
- It is a seat belt, not a backup. Keep pushing your work.

## Turn it off

Set `features.rmGuard = false` ([how](toggle-features.md)) and run `chezmoi apply`, then delete `~/.local/bin/rm` (chezmoi stops managing it but doesn't delete it).
