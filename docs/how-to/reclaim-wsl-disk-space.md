# Reclaim disk space on WSL2

WSL2 disks grow but never shrink by themselves. `wsl-cleanup` finds the usual space hogs safely, and then tells you how to shrink the virtual disk. Every option is listed in the [`wsl-cleanup` reference](../reference/wsl-cleanup.md).

## 1. See what can go

```bash
wsl-cleanup
```

This shows free space and a **dry run** of the safe tasks (builds, venvs, caches, vscode). Nothing is deleted.

## 2. Delete

```bash
wsl-cleanup all --apply              # builds + venvs + caches + vscode
# or choose:
wsl-cleanup builds venvs --apply
```

Need to know what is big first? `wsl-cleanup top` lists the largest directories in `~`. It is slow because it walks the whole home directory.

## 3. Trim large clones (optional)

```bash
wsl-cleanup git-trim --repo ~/git-repos/big-repo           # dry run
wsl-cleanup git-trim --repo ~/git-repos/big-repo --apply
```

This cuts history down to one commit. It refuses when the repository has unpushed commits, stashes, extra worktrees or a detached HEAD. Get the history back later with `git fetch --unshallow`.

## 4. System-level cleanup

```bash
wsl-cleanup system
```

This prints the `sudo` commands (apt cache, journal, root-owned files) for you to review and run. The script never runs sudo itself.

## 5. Shrink the virtual disk on Windows

Deleting files only frees space **inside** the distro. To give it back to Windows:

```bash
wsl-cleanup compact
```

Follow the printed steps: `fstrim` inside WSL, `wsl --shutdown`, then `Optimize-VHD` (or `diskpart`) in an elevated PowerShell.
