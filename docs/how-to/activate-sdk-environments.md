# Activate ROS 2, Zephyr, CodeFusion Studio or the Maxim SDK

SDK environments are heavy and change `PATH`, so they are **not** loaded at startup. Each has a command that activates it in the current shell only. They are defined in `~/.config/zsh/50-environments.zsh`.

| Command | Activates | Expects |
| --- | --- | --- |
| `ros2-env` | ROS 2 Humble, plus ros2/colcon completion | `/opt/ros/humble/local_setup.zsh` and `register-python-argcomplete3` |
| `zephyr-env` | Zephyr (`zephyr-env.sh`), the SDK venv and the bundled tools on `PATH` | `$ZEPHYR_BASE` (default `~/analog/cfs/1.1.0/SDK/zephyr/zephyr`) |
| `cfs-env` | CodeFusion Studio's `cfsutil` and its tools on `PATH` | `$CFS_HOME` (default: the newest `~/analog/cfs/<version>`) |
| `maxim-env` | The Maxim SDK `setenv.sh` | `$MAXIM_PATH` (default `~/MaximSDK`) |

Each command prints a clear error and changes nothing when its SDK is missing.

For code completion in these SDKs, see [Embedded C in Neovim](develop-in-neovim.md#embedded-c-zephyr-codefusion-studio-maxim-sdk).

## Use a different SDK location or version

Set the variable before activating, for one shell or permanently in `~/.config/zsh/local.zsh`:

```zsh
export CFS_HOME=~/analog/cfs/2.4.0
export ZEPHYR_BASE=~/zephyrproject/zephyr
```

`ros2-env` also sets `UROS_WS` and `ADI_ROS2` (override them the same way), `LIBGL_ALWAYS_SOFTWARE=1` for WSLg, and `MAKEFLAGS=-l2`.

## Install CodeFusion Studio

Turn on `features.cfs` ([how](toggle-features.md)) and run `chezmoi apply`:

- It downloads the version in `home/.chezmoidata/packages.yaml` (currently 2.4.0) and checks it against `cfs.sha256`.
- It installs it silently, accepting the license.
- It also sets up the VS Code extension and the Claude Code debug server.

See [Debug ADI boards from WSL](debug-adi-boards-from-wsl.md).

To move to a new version, change `cfs.version` and `cfs.sha256` in `packages.yaml`. `cfs-env` picks the newest installed version unless `CFS_HOME` is set.

## Use project-specific tools with an SDK

Run the SDK activation inside a project-local `.envrc` so it happens automatically on `cd` ([direnv](per-project-tool-versions.md#set-environment-variables-per-directory)). The activation functions are zsh functions, so call `source_env` with the SDK's own shell script instead:

```bash
# .envrc
source_env ~/analog/cfs/1.1.0/SDK/zephyr/zephyr/zephyr-env.sh
```
