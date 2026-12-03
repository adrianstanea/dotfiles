# Pin tool versions per project

mise, direnv and just together cover a project's tool versions, environment variables and commands. All three are installed globally.

## Pin Node (or another tool) for one repository

```bash
cd ~/git-repos/some-project
mise use node@22          # writes mise.toml in this directory
node -v                   # 22.x here, the global LTS elsewhere
```

Existing `.nvmrc` and `.node-version` files are honoured as they are (`idiomatic_version_file_enable_tools = ["node"]`), so repositories that used nvm keep working.

A `mise.toml` can pin any registry tool:

```toml
[tools]
node = "22"
just = "1.40"
```

Run `mise install` once after cloning a repository that has one. mise asks you to trust a new config file the first time (`mise trust`).

> Python: keep using **uv** (`uv python pin 3.12`, `uv sync`). mise is configured not to manage Python.

## Set environment variables per directory

With mise (no extra file):

```toml
# mise.toml
[env]
DATABASE_URL = "postgres://localhost/dev"
_.path = ["./scripts"]
```

With direnv, the common format other people's repositories use:

```bash
echo 'export AWS_PROFILE=dev' > .envrc
direnv allow              # required after every edit to .envrc
```

Both unload the variables when you `cd` out.

## Add project commands with just

```make
# justfile
default:
    @just --list

build:
    cmake -B build && cmake --build build

flash: build
    west flash
```

```bash
just            # lists the recipes
just flash      # runs build, then flash
```

mise has its own task runner (`[tasks]` in `mise.toml`, run with `mise run`). Use whichever the project already uses.
