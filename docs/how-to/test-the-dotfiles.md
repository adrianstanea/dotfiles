# Test the dotfiles

Every change runs through the same checks locally, at commit time and in CI. The checks are [mise](https://mise.jdx.dev) tasks in `mise.toml`, which also pins the tools they use.

## Run the checks

```bash
cd ~/git-repos/adrianstanea/dotfiles
mise install           # once: installs the pinned chezmoi, shellcheck, shfmt, bats, actionlint, prek, uv
mise run test          # render + lint + bats; what CI runs
```

| Task | What it does |
| --- | --- |
| `mise run render` | Renders every template with each config in `tests/fixtures/` into `.cache/tests/<fixture>/`. A template error fails the task. |
| `mise run lint` | `render`, then shellcheck over shell sources, bats files and every rendered script, `shfmt -i 2 -ci -d`, and actionlint |
| `mise run fmt` | Rewrites shell sources with shfmt |
| `mise run test` | `lint`, then the bats suites in `tests/bats/` |

Rendered output is what chezmoi would run, so shellcheck sees the real script for each fixture, including the branches a template switches off.

## Fixtures

Each file in `tests/fixtures/` is a chezmoi config whose `[data]` section stands in for the answers `chezmoi init` records. `all-on.toml` enables every feature and `all-off.toml` disables them all. When you add a feature flag, add it to both, or rendering fails on a missing key.

## Commit-time hooks

prek runs gitleaks, `mise run lint` and the bats suites before each commit (`.pre-commit-config.yaml`). chezmoi installs the hooks on every machine; install them by hand with `prek install`.

## Add a test

Put user-facing behaviour of a `~/.local/bin` script in a bats file under `tests/bats/`. Call the source file with `bash`, because the source isn't executable until chezmoi deploys it, and point `HOME` at `$BATS_TEST_TMPDIR` so nothing touches the real home.
