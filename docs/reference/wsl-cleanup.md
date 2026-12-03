# `wsl-cleanup`

Reclaims disk space in a WSL2 distro. Source: `home/dot_local/bin/executable_wsl-cleanup`. It works on its own, with bash, find and du, plus git and python3 when available. **Every task is a dry run unless `--apply` is given.** It never runs sudo and never touches Docker data. For a walkthrough, see [Reclaim disk space on WSL2](../how-to/reclaim-wsl-disk-space.md).

```text
wsl-cleanup [options] [task...]
```

## Tasks

| Task | What it removes / does |
| --- | --- |
| `report` (default) | Free space, then a dry run of `builds`, `venvs`, `caches` and `vscode` |
| `top` | Lists the largest directories in `~` (slow) |
| `builds` | `build`, `_build`, `install`, `log` and `target` directories that have a build-system marker (`CMakeCache.txt`, `COLCON_IGNORE`, `CACHEDIR.TAG`, …) and no git-tracked files |
| `venvs` | `.venv` / `venv` directories (anything with a `pyvenv.cfg`) |
| `caches` | `.mypy_cache`, `.ruff_cache`, `.pytest_cache`, VS Code IntelliSense databases, and `~/.cache/{pip,uv,ccache,pre-commit,puppeteer,vscode-cpptools,node-gyp}` plus `~/.npm/_cacache` |
| `vscode` | Old VS Code server extension versions, the VSIX cache and Copilot's local indexes |
| `git-trim` | Cuts each `--repo` down to one commit; refuses repos with unpushed commits, stashes, extra worktrees, a detached HEAD, or a HEAD the remote can't serve |
| `system` | Prints the sudo commands for apt, the journal and root-owned files |
| `compact` | Prints the `fstrim` and `Optimize-VHD` / `diskpart` steps that shrink the VHDX |
| `all` | `builds` + `venvs` + `caches` + `vscode` |

## Options

| Option | Effect |
| --- | --- |
| `--apply` | Delete for real |
| `--root DIR` | Directory to scan (repeatable). Default: `~/git-repos ~/code ~/tmp ~/ros2_ws ~/.claude` |
| `--repo DIR` | Repository for `git-trim` (repeatable) |
| `--all-items` | List every item, not just the 15 largest |
| `-h`, `--help` | Help |
