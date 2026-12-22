# Contribute to the dotfiles

Changes should keep the source of truth clear: chezmoi templates and
`.chezmoidata` describe user configuration, mise declares user tools, and
Ansible roles own system-level state.

## Set up the checkout

```bash
git clone https://github.com/adrianstanea/dotfiles.git ~/git-repos/adrianstanea/dotfiles
cd ~/git-repos/adrianstanea/dotfiles
mise install
```

The repository pins the tools used for rendering, linting, tests, and docs.
The pre-commit hooks are installed by chezmoi; if needed, run `prek install`.

## Before committing

```bash
mise run test
mise run docs:build
```

`mise run test` renders every template fixture, lints shell and Ansible,
validates GitHub Actions workflows, runs the Python settings-merge tests, and
runs the bats suite. The CI workflow runs the same task.

For a full install test, Docker is required:

```bash
mise run test:container
```

This runs the container-profile install/apply checks for Ubuntu 24.04, Debian
12, Arch, and `devcontainers/base`. It verifies chezmoi state, reruns
provisioning to check Ansible idempotence, and checks expected commands. It
does not change the host. The disposable test skips optional third-party
skills that require GitHub authentication; it does not pass a GitHub token
into the container.

If your network intercepts TLS, set `TEST_CA_DIR` to a directory containing
the `.crt` trust certificates, then run:

```bash
TEST_CA_DIR=/path/to/certificates mise run test:container
```

The harness installs those certificates only in disposable containers. Keep
private network certificates out of the repository.

## Make focused changes

- When adding a feature flag, register its defaults in
  `home/.chezmoidata/profiles.yaml` and update the test fixtures.
- When changing an Ansible role, run `mise run provision --check --diff` on a
  suitable test machine or container. Keep tasks idempotent and mark only
  privileged tasks with `become`.
- When a `run_onchange_` script relies on an external helper or input file,
  include its hash in the rendered script so edits trigger a rerun.
- Test settings transformations in `tests/python/` rather than duplicating
  merge behavior in shell.
- Update the matching reference page and docs navigation when adding a
  documented feature or page.

See the [architecture explanation](../explanation/architecture.md) for the
division between chezmoi, mise, and Ansible.
