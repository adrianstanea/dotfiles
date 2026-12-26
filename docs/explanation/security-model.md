# Security model: secrets, downloads and deletion

A dotfiles repository is public by nature and runs code with your privileges on every machine. Three risks matter most:
- **leaking secrets** into a repository;
- **running something other than what you meant to download**;
- **destroying work** that can't be recovered.

## Secrets never enter the repository

Secrets have dedicated, untracked homes: gh's `hosts.yml` for GitHub tokens, `~/.zshrc.secrets` (mode 600) for everything else, and `~/.gitconfig.local` for Git. The repository ignores these names twice, in `.gitignore` (Git) and `.chezmoiignore` (chezmoi), so neither tool can pick them up by accident. The templates that `run_once_after_90-create-local-settings.sh` writes are comment-only and never overwrite an existing file.

Because mistakes happen anyway, leaks are caught in three independent layers:

| Layer | Catches | Bypassed by |
| --- | --- | --- |
| pre-commit hook (gitleaks) | A secret in a staged change | `git commit --no-verify` |
| CI (gitleaks + TruffleHog, also weekly on full history) | Anything that reached a push or PR, including `--no-verify` commits; TruffleHog also checks whether a credential is **live** | nothing, but it runs after the push |
| GitHub push protection | Known token formats, rejected before they land | allow-listing in the UI |

`.gitleaks.toml` adds two rules on top of the defaults: credentials embedded in URLs (`https://<user>:<token>@<host>`, `https://<token>@<host>`). These are a common leak path in Git remotes and scripts, and the default rules miss them when the token has no recognizable prefix.

If a secret does get committed, **rotate it first**. Rewriting history doesn't help once it has been pushed.

## Downloads are verified

Installers fetch release binaries over HTTPS and **check a checksum before installing**:

| Installer | Verification |
| --- | --- |
| mise | sha256 per architecture pinned in `home/.chezmoidata/tools.yaml` |
| mise tools (uv, bun, Neovim, the Copilot CLI, fastfetch, the CLI toolset, ...) | Checksums from the aqua registry or the release, plus signatures and GitHub attestations where the project publishes them |
| gh | Signed apt repository, or the release checksum file for the tarball |

Nothing is installed with `curl | sh`. `install` downloads a pinned chezmoi release and checks its sha256 before running it. Oh My Zsh and its plugins are chezmoi externals fetched as archives of pinned commits (`ohMyZsh` in `home/.chezmoidata/tools.yaml`), so an upstream change reaches a machine only when a ref is bumped here. The zellij plugin `vim-zellij-navigator` is a release binary pinned by version and sha256 (`zellijNavigator`). It asks for permission to read the running command and to write to panes, which you grant once.

## Least privilege

Everything that can live in `~/.local` does, so most installers never ask for sudo. Everything that needs root is one Ansible playbook (`ansible/`), so sudo is asked for once per run and only tasks marked `become` use it; the roles are listed in [chezmoi scripts](../reference/chezmoi-scripts.md#system-provisioning-ansible). Its downloads are pinned too: the gh apt key, the Git tarball, rustup-init and the CFS installer are checked against sha256 values in `.chezmoidata`. `wsl-cleanup` never runs sudo; it prints the privileged commands for you to review.

## Secret scanning beyond this repository

The same gitleaks check protects **every** repository on the machine, through a global, config-based Git hook (Git 2.54+). Older approaches each had a cost:

- A global `core.hooksPath` disables every repository's own `.git/hooks`, and makes `pre-commit install` refuse to run.
- A Git template directory only reaches new clones.

Config-based hooks run alongside both, so work repositories with their own pre-commit setup keep working unchanged.

The hook is a convenience layer, not a control: `--no-verify` skips it. Repositories that matter should still have CI scanning, as this one does.

## GitHub publication requires approval

AI agents may prepare commits, branches, titles and pull request descriptions.
They must not publish a pull request without a separate, explicit approval.
The dotfiles enforce that boundary in five layers:

1. VS Code starts Copilot with manual permissions and global auto-approval off.
2. Known GitHub and GitKraken pull request creation tools must request manual
   approval even if a broad tool approval was saved previously.
3. The GitHub Pull Requests extension's AI chat tools and autonomous coding
   agent are disabled. Human-operated pull request UI remains available.
4. Terminal rules require confirmation for every `gh` command and for direct
   `curl` or `wget` access to GitHub's API.
5. User-level instructions tell Copilot, Codex and Claude that preparing a
   draft is not authorization to create it. Approval is single-use and applies
   only to the repository, branches and publication state just confirmed.

The VS Code policy is written to each detected local or remote Machine settings
file by `run_onchange_after_40-configure-ai-approval-policy.sh.tmpl`. It preserves
unrelated settings and refuses JSON files it cannot parse safely.

These controls deliberately complement each other. Instructions guide agent
behavior, extension settings remove known publishing tools, and terminal rules
show an approval prompt for shell-based alternatives. No token with write
access can be made intrinsically aware of whether its caller is human or AI,
so use the same credential carefully outside agent-enabled sessions.

## Commit messages carry no AI attribution

AI tools tend to add `Co-authored-by:` trailers or "Generated with …" lines to the commits they make. The global commit policy rejects both in every repository, so authorship stays with the person who signs off (`Signed-off-by`, added automatically). The same hook enforces the `type(scope): Summary` format from the ai-config project, so history stays uniform and reviewable. Repositories with an established convention of their own opt out of the format, but not of the co-author ban.

## Accidental deletion

The most destructive everyday command is `rm -rf` with a wrong path, a stray space, or an empty variable (`rm -rf "$DIR/"`). AI agents running shell commands widen the risk. The rm guard is built around one question: **can this be restored?**

- **Protected locations** (home, `~/git-repos` and its account directories, credential directories) can never be removed recursively, nor can any directory that contains them. That covers `rm -rf ~`, `rm -rf /home` and `rm -rf ~/git-repos/*`.
- **Git work** is checked against what the remote can give back. A clean, pushed clone or ignored build output is restorable, so it may go. Uncommitted, untracked, stashed or unpushed work is not, so it may not.

It is a `PATH` wrapper, not a shell alias, so scripts and agents launched from your shell get it too. It costs about 2 ms per call and adds nothing to non-recursive `rm`. `sudo` and absolute `/usr/bin/rm` calls bypass it on purpose, which leaves a deliberate escape hatch.

## Scanning your projects

`sec-scan` bundles scanners that cover different failure modes:

- secrets: gitleaks, and trufflehog, which checks whether a credential is live;
- vulnerable dependencies: osv-scanner, using the [OSV](https://osv.dev) database;
- infrastructure and container misconfiguration: trivy;
- shell bugs: shellcheck;
- GitHub Actions weaknesses: actionlint and zizmor. Workflows are a common supply-chain entry point.

All of them run locally and offline-capable, except trufflehog's verification and the databases' first download, and none needs an account.

### Considered, not integrated

These are worth adopting when a need appears:

| Tool | Why you might add it |
| --- | --- |
| [Semgrep](https://github.com/semgrep/semgrep) | SAST rules for Python, C/C++, JS. Install with `uv tool install semgrep`; the best rules need a free account |
| [grype](https://github.com/anchore/grype) / [syft](https://github.com/anchore/syft) | SBOM generation and image CVE scanning (overlaps with trivy) |
| [age](https://github.com/FiloSottile/age) + [chezmoi encryption](https://www.chezmoi.io/user-guide/encryption/age/) | Commit **encrypted** secrets to this repo instead of keeping untracked files per machine |
| [sops](https://github.com/getsops/sops) | Encrypted YAML/JSON secrets in project repositories |
| SSH commit signing (`gpg.format = ssh`) | Verified commits on GitHub; needs a signing key per machine |
| [cosign](https://github.com/sigstore/cosign) | Verify signed container images and release artifacts |

## What the editor runs and shares

- **clangd runs cross-compilers** to learn their system headers. The allow-list in `lua/configs/lspconfig.lua` covers only vendor SDK and system toolchain directories. Never add a project directory: a repository could then ship a "compiler" that runs when you open a file.
- **Claude Code in Neovim** (`claudecode.nvim`) starts a server on `127.0.0.1`, protected by a token in `~/.claude/ide/`, only after you press one of its keys. Selection tracking is off. A connected Claude can still read open files and diagnostics, so do not start it where contents must not leave the machine.
- **direnv** loads a project's `.envrc` into Neovim only after `direnv allow`.
- **Plugins are third-party code** that runs as you. `lazy-lock.json` pins them; review an update before recording it.

## Further reading

- [gitleaks](https://github.com/gitleaks/gitleaks) · [TruffleHog](https://github.com/trufflesecurity/trufflehog) · [GitHub push protection](https://docs.github.com/en/code-security/secret-scanning/push-protection-for-repositories-and-organizations)
