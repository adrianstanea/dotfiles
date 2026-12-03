# Debug ADI boards from WSL with CodeFusion Studio and Claude Code

CodeFusion Studio (CFS) has an AI Debug Assistant: an MCP server inside the CFS VS Code extension that lets Claude Code drive a live debug session. It can set breakpoints, read registers and memory, and analyse Arm and RISC-V faults. On WSL, everything must run on the Linux side: the extension, the MCP server, OpenOCD and the USB debug probe. If they are split across Windows and WSL, `localhost` doesn't connect them.

`features.cfs` sets all of this up. This page lists what it does and the steps that stay manual.

## Set it up

1. Turn on `features.cfs` ([how](toggle-features.md)) and run `chezmoi apply`.
   - `run_onchange_install-cfs.sh` downloads the installer from `cfs.installerUrl` into `~/Downloads`, checks it against `cfs.sha256`, and installs it silently into `~/analog/cfs/<version>`. This accepts the [CFS license](https://download.analog.com/codefusion-studio/versions.html).
   - `run_onchange_after_configure-cfs.sh` then does four things:
     - installs the bundled extension into the VS Code **server** in WSL;
     - sets `cfs.mcp.port` (`cfs.mcpPort`, default 56448) and `cfs.mcp.runOnActivation` in `~/.vscode-server/data/Machine/settings.json`;
     - registers the server with Claude Code as `cfs-debug` (user scope);
     - installs a udev rule, `/etc/udev/rules.d/60-adi-debug-probes.rules`, for every probe in `cfs.debugProbes` (needs sudo).
2. Share each probe with WSL **once**. Plug it in, then in an administrator terminal on Windows run:

   ```powershell
   usbipd bind --hardware-id 0d28:0204   # MAX32625PICO (DAPLink): Arm SWD
   usbipd bind --hardware-id 15ba:002b   # Olimex ARM-USB-OCD-H: RISC-V JTAG
   usbipd bind --hardware-id 0403:6015   # FT231X USB-UART bridge on the EV kit: serial console
   ```

For the MAX78002EVKIT: the PICO's 10-pin cable goes to **JH8** (Arm SWD), the Olimex goes through its ARM-JTAG-20-10 adapter to **JH5** (RISC-V JTAG), and **CN2** is the USB-UART bridge (UART0 with JP20 installed, the default; UART1 with JP23). Power the kit from **J1** (5V) with **SW1** on. The PICO and the Olimex don't power the board.

## Every session

```bash
adi-usb-attach            # attach every known probe that is plugged in (--list shows their state)
code ~/path/to/project    # the CFS extension starts the MCP server on activation
claude mcp list           # cfs-debug should show as connected
```

Start a debug session in VS Code (F5, or ask Claude Code to call `debug_start`). Then ask, for example, "What is the current execution state of the target?".

## Notes

- **Another probe:** add it to `cfs.debugProbes` (name, vid, pid) and run `chezmoi apply`. `adi-usb-attach --hwid <name>` attaches only that one; `--auto` keeps one probe attached across board resets.
- **Windows VS Code:** an older CFS extension installed there is ignored inside WSL windows, so you don't need to uninstall it.
- **When the MCP isn't connected:**
  - VS Code must be open with the extension active.
  - Run `(CFS) MCP: Server Status` from the Command Palette.
  - The port must match `cfs.mcpPort`.
- **Newer CFS release:** change `cfs.version` and `cfs.sha256` in `home/.chezmoidata/packages.yaml`. If you don't know the checksum yet, set it to `"PENDING"` and the installer prints the value to pin.
- **CFS skills for Claude Code:** the CFS skills (`cfs-cli`, `cfs-workspace-bootstrap`, `cfs-ai-evaluation`) are a Claude Code plugin from ADI's AI Marketplace at <https://www.analog.com/build/>. Enable them per project, not here.
