# Activate ROS 2, Zephyr, CodeFusion Studio or the Maxim SDK

SDK environments are heavy and change `PATH`, so they are **not** loaded at startup. Each has a command that activates it in the current shell only. They are defined in `~/.config/zsh/50-environments.zsh`.

| Command | Activates | Expects |
| --- | --- | --- |
| `ros2-env` | ROS 2 Humble, plus ros2/colcon completion | `/opt/ros/humble/local_setup.zsh` and `register-python-argcomplete3` |
| `zephyr-env` | Zephyr (`zephyr-env.sh`), the SDK venv and the bundled tools on `PATH` | `$ZEPHYR_BASE` (default `~/analog/cfs/1.1.0/SDK/zephyr/zephyr`) |
| `cfs-env` | CodeFusion Studio's `cfsutil` and its tools on `PATH` | `$CFS_HOME` (default `~/analog/cfs/2.3.0`) |
| `maxim-env` | The Maxim SDK `setenv.sh` | `$MAXIM_PATH` (default `~/MaximSDK`) |

Each command prints a clear error and changes nothing when its SDK is missing.

## Use a different SDK location or version

Set the variable before activating, for one shell or permanently in `~/.config/zsh/local.zsh`:

```zsh
export CFS_HOME=~/analog/cfs/2.4.0
export ZEPHYR_BASE=~/zephyrproject/zephyr
```

`ros2-env` also sets `UROS_WS` and `ADI_ROS2` (override them the same way), `LIBGL_ALWAYS_SOFTWARE=1` for WSLg, and `MAKEFLAGS=-l2`.

## Install CodeFusion Studio

The installer needs a myAnalog login, so it can't be downloaded automatically.

1. Download the version from `home/.chezmoidata/packages.yaml` (currently 2.3.0) from the [CodeFusion Studio install page](https://developer.analog.com/docs/codefusion-studio/latest/user-guide/installation/install-cfs/).
2. Save it as `~/Downloads/CodeFusionStudio_2.3.0.run`.
3. Turn on `features.cfs` ([how](toggle-features.md)) and run `chezmoi apply`. The installer runs silently and accepts the license.
4. Install the VS Code extension it prints, then run `cfs-env`.

To move to a new version, change `cfs.version` in `packages.yaml` and point `CFS_HOME` at it.

## Use project-specific tools with an SDK

Run the SDK activation inside a project-local `.envrc` so it happens automatically on `cd` ([direnv](per-project-tool-versions.md#set-environment-variables-per-directory)). The activation functions are zsh functions, so call `source_env` with the SDK's own shell script instead:

```bash
# .envrc
source_env ~/analog/cfs/1.1.0/SDK/zephyr/zephyr/zephyr-env.sh
```
