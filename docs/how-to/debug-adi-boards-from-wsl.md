# Debug ADI boards from WSL with CodeFusion Studio and Claude Code

CodeFusion Studio (CFS) has an AI Debug Assistant: an MCP server inside the CFS VS Code extension that lets Claude Code drive a live debug session. It can set breakpoints, read registers and memory, and analyse Arm and RISC-V faults. On WSL, everything must run on the Linux side: the extension, the MCP server, OpenOCD and the USB debug probe. If they are split across Windows and WSL, `localhost` doesn't connect them.

`features.cfs` sets all of this up. This page lists what it does and the steps that stay manual.

## Set it up

1. Turn on `features.cfs` ([how](toggle-features.md)) and run `chezmoi apply`.
   - The `cfs` Ansible role downloads the installer from `cfs.installerUrl` into `~/Downloads`, checks it against `cfs.sha256`, and installs it silently into `~/analog/cfs/<version>`. This accepts the [CFS license](https://download.analog.com/codefusion-studio/versions.html).
   - The `udev` role installs a udev rule, `/etc/udev/rules.d/60-adi-debug-probes.rules`, for every probe in `cfs.debugProbes`, and adds you to `plugdev` and `dialout` (log in again afterwards). The rule gives group `plugdev` access and creates stable names; see [Stable device names](#stable-device-names).
   - `run_onchange_after_41-configure-cfs.sh` then does three things:
     - installs the bundled extension into the VS Code **server** in WSL;
     - sets `cfs.mcp.port` (`cfs.mcpPort`, default 56448) and `cfs.mcp.runOnActivation` in `~/.vscode-server/data/Machine/settings.json`;
     - registers the server with Claude Code as `cfs-debug` (user scope).
2. Share each probe with WSL **once**. Plug it in, then in an administrator terminal on Windows run:

   ```powershell
   usbipd bind --hardware-id 0d28:0204   # MAX32625PICO (DAPLink): Arm SWD
   usbipd bind --hardware-id 15ba:002b   # Olimex ARM-USB-OCD-H: RISC-V JTAG
   usbipd bind --hardware-id 0403:6015   # FT231X USB-UART bridge on the EV kit: serial console
   ```

For the MAX78002EVKIT: the PICO's 10-pin cable goes to **JH8** (Arm SWD), the Olimex goes through its ARM-JTAG-20-10 adapter to **JH5** (RISC-V JTAG), and **CN2** is the USB-UART bridge (UART0 with JP20 installed, the default; UART1 with JP23). Power the kit from **J1** (5V) with **SW1** on. The PICO and the Olimex don't power the board.

## Every session

```bash
adi-usb-attach --auto     # attach every known probe that is plugged in and keep re-attaching
                          # them after resets (Ctrl+C stops); plain adi-usb-attach attaches once
code ~/path/to/project    # the CFS extension starts the MCP server on activation
claude mcp list           # cfs-debug should show as connected
```

`adi-usb-attach` attaches by hardware ID (VID:PID), not by bus ID. A bus ID such as `9-4` belongs to a USB port, so it changes when a probe moves to another port; `usbipd attach --busid` from Windows breaks then. If a probe doesn't come back after moving it to another port, stop `--auto` and start it again.

## Stable device names

Kernel names (`/dev/ttyUSB0`, `/dev/ttyUSB1`, `/dev/hidraw0`, ...) depend on attach order. The udev rule adds names under `/dev/adi/` that don't, built from each probe's `name` in `cfs.debugProbes`:

| Probe | Name | Points at |
|---|---|---|
| `daplink` (MAX32625PICO) | `/dev/adi/daplink-hid` | its CMSIS-DAP HID interface |
| | `/dev/adi/daplink-uart` | its own CDC serial port (not wired to the target through the SWD cable) |
| `olimex` (ARM-USB-OCD-H) | `/dev/adi/olimex-uart` | FT2232H channel B; channel A is the JTAG engine OpenOCD uses |
| `ft231x` (EV kit USB-UART bridge) | `/dev/adi/ft231x-uart` | the board console, e.g. MAX78002EVKIT CN2 -> UART0 |

OpenOCD doesn't use these names: it finds probes by VID:PID. With two probes of the same kind plugged in, use `/dev/serial/by-id/` (the names include the serial number) for serial ports and `adapter serial <serial>` in OpenOCD.

Start a debug session in VS Code (F5, or ask Claude Code to call `debug_start`). Then ask, for example, "What is the current execution state of the target?".

## Notes

- **Another probe:** add it to `cfs.debugProbes` (name, vid, pid) and run `chezmoi apply`. `adi-usb-attach --hwid <name>` (`daplink`, `olimex`, `ft231x`) acts on that probe only.
- **Windows VS Code:** an older CFS extension installed there is ignored inside WSL windows, so you don't need to uninstall it.
- **A serial port is in group `dialout`, not `plugdev`.** The EV kit's FT231X tty does this on every attach, even though the udev rule ends in `plugdev` when dry-run with `udevadm test`. Something resets the group about 0.1 s after the rule runs. Join `dialout` once with `sudo usermod -aG dialout $USER`, then run `wsl --shutdown` from Windows or open a new login shell. The configure script reminds you if you aren't in the group. Until then, `sudo udevadm trigger --action=add /sys/class/tty/ttyUSB1` fixes it until the next unplug.
- **When the MCP isn't connected:**
  - VS Code must be open with the extension active.
  - Run `(CFS) MCP: Server Status` from the Command Palette.
  - The port must match `cfs.mcpPort`.
- **Newer CFS release:** change `cfs.version` and `cfs.sha256` in `home/.chezmoidata/packages.yaml`. Get the checksum with `sha256sum` on the downloaded installer; ADI doesn't publish one.
- **CFS skills for Claude Code:** the CFS skills (`cfs-cli`, `cfs-workspace-bootstrap`, `cfs-ai-evaluation`) are a Claude Code plugin from ADI's AI Marketplace at <https://www.analog.com/build/>. Enable them per project, not here.
