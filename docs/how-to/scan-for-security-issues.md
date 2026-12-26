# Scan for security issues

Two things are set up by `features.securityTools` (default on): a **secret scan on every commit in every repository**, and **`sec-scan`**, which runs all local scanners over a project in one go.

## Every commit is scanned for secrets

A global, config-based Git hook (`[hook "secret-scan"]` in `~/.gitconfig`) runs `~/.local/bin/git-secret-scan` before each commit. That runs gitleaks over the staged changes. It runs **in addition to** each repository's own hooks and the pre-commit framework, so nothing in your repositories needs changing.

```text
RuleID:      stripe-access-token
File:        config.ini
Fingerprint: config.ini:stripe-access-token:1

git-secret-scan: commit blocked, the staged changes look like they contain a secret.
```

| Situation | Do this |
| --- | --- |
| It's a real secret | Remove it from the change. If it was ever pushed anywhere, **rotate it** |
| False positive, one line | Add a `gitleaks:allow` comment on that line |
| False positive, keep it for good | Add the printed `Fingerprint` to `.gitleaksignore` in the repository root, and commit that file |
| Skip once, on purpose | `SKIP_GITLEAKS=1 git commit ...` (or `--no-verify`, which skips all hooks) |
| Project-specific rules | A `.gitleaks.toml` in the repository root is picked up automatically |

Check that the hook is active in a repository with `git hook list pre-commit --show-scope`. The hook needs **Git 2.54 or newer** (config-based hooks). Older Git, for example a distro Git in a container, silently ignores it.

## Every commit gets basic file checks

`features.fileGuard` adds a second global hook, `[hook "file-guard"]`, that runs `~/.local/bin/git-file-guard`. It runs the [prek](https://prek.j178.dev) builtins listed in `~/.config/prek/global-hooks.toml` over the staged files:

| Check | Blocks |
| --- | --- |
| `check-merge-conflict` | Conflict markers left in a file during a merge or rebase |
| `check-added-large-files` | New files over 1024 KB (Git LFS files are exempt) |
| `check-case-conflict` | Names that collide on case-insensitive filesystems |
| `destroyed-symlinks` | A symlink accidentally replaced by a regular file |
| `detect-private-key` | Private key blocks |

| Situation | Do this |
| --- | --- |
| Skip one check once | `SKIP=check-added-large-files git commit ...` |
| Skip all of them once | `SKIP_FILE_GUARD=1 git commit ...` |
| Turn them off for a repository | `git config hook.file-guard.enabled false` |

The checks never rewrite files and need no network. prek stashes unstaged changes while they run and restores them afterwards.

`~/.config/prek/prek.toml` separately sets the defaults for `prek update` in every project: releases younger than 7 days are skipped, and revisions are pinned to commit hashes.

## Scan a whole project

```bash
cd ~/git-repos/some-project
sec-scan            # everything
sec-scan --quick    # skip the slow ones (trufflehog, trivy)
sec-scan path/to/project
```

| Check | Tool | Finds |
| --- | --- | --- |
| Secrets in history and working tree | gitleaks | Keys and tokens, including ones committed long ago |
| Live credentials | trufflehog | Secrets confirmed to still work against the provider |
| Dependencies | osv-scanner | Known CVEs in `package-lock.json`, `uv.lock`, `requirements.txt`, `Cargo.lock`, `go.mod`, … |
| Misconfiguration | trivy | Dockerfile, compose, Kubernetes, Terraform and Helm issues |
| Shell scripts | shellcheck | Quoting bugs and unsafe patterns in `*.sh` and scripts with a shell shebang (chezmoi `.tmpl` files skipped) |
| GitHub Actions | actionlint, zizmor | Workflow errors; script injection, over-broad permissions, unpinned actions, persisted credentials |

The exit status is non-zero when any scanner reports something, so `sec-scan --quick` also works as a CI step or a `just` recipe.

## Use the scanners on their own

```bash
osv-scanner scan source -r .                  # dependency CVEs
osv-scanner fix ...                           # suggest upgrades (npm, Maven)
trivy image python:3.12-slim                  # scan a container image before using it
trivy fs --scanners vuln,misconfig .          # vulnerabilities and misconfig together
zizmor --fix=safe .github/workflows           # apply zizmor's safe auto-fixes
gitleaks git --log-opts=--all --redact .      # full-history secret scan
trufflehog git https://github.com/org/repo --results=verified
```

trivy downloads its vulnerability database on first use (a few hundred MB, cached in `~/.cache/trivy`).
