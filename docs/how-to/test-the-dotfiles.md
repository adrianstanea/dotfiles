# Test the dotfiles

Every change runs through the same checks locally, at commit time and in CI. The checks are [mise](https://mise.jdx.dev) tasks in `mise.toml`, which also pins the tools they use.

## Run the checks

```bash
cd ~/git-repos/adrianstanea/dotfiles
mise install           # once: installs chezmoi, shellcheck, shfmt, bats, pytest, actionlint, prek, uv, ansible-lint
mise run test          # render + lint + pytest + bats; what CI runs
```

| Task | What it does |
| --- | --- |
| `mise run render` | Renders every template with each config in `tests/fixtures/` into `.cache/tests/<fixture>/`. A template error fails the task. |
| `mise run lint` | `render`, then shellcheck over shell sources, bats files and every rendered script, `shfmt -i 2 -ci -d`, actionlint, and ansible-lint (production profile) over `ansible/` |
| `mise run fmt` | Rewrites shell sources with shfmt |
| `mise run test:python` | Runs the Python settings-merge tests with pytest |
| `mise run test` | `lint`, pytest in `tests/python/`, then bats in `tests/bats/` |
| `mise run test:container` | Runs the install/apply/idempotence checks in all four supported container images; requires Docker |

Rendered output is what chezmoi would run, so shellcheck sees the real script for each fixture, including the branches a template switches off.

## Fixtures

Each file in `tests/fixtures/` is a chezmoi config whose `[data]` section stands in for the answers `chezmoi init` records, plus `[data.facts]` overrides that pretend to be another machine: an Arch workstation with every opt-in on, Ubuntu on WSL, a Debian dev container, the minimal profile, and a `legacy` config written before profiles existed. Add a fixture when a template branches on a new fact or profile.

## Commit-time hooks

prek runs gitleaks, YAML, TOML and JSON syntax checks, `mise run lint` (which includes zizmor), pytest and the bats suites before each commit (`.pre-commit-config.yaml`). chezmoi installs the hooks on every machine; install them by hand with `prek install`.

## Add a test

Put user-facing behaviour of a `~/.local/bin` script in a bats file under `tests/bats/`. Call the source file with `bash`, because the source isn't executable until chezmoi deploys it, and point `HOME` at `$BATS_TEST_TMPDIR` so nothing touches the real home.
