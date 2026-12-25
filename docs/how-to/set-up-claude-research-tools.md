# Set up Claude Code research and ML tools

The `claudeResearch` feature registers three things with Claude Code at user scope:

| Tool | What it adds | Notes |
| --- | --- | --- |
| `arxiv` MCP server | Search, download and read arXiv papers | Pinned version run by `uvx`; no credentials; contacts arxiv.org and caches PDFs in `~/.arxiv-mcp-server`. Apache-2.0, [source](https://github.com/blazickjp/arxiv-mcp-server) |
| `cfs-skills` plugin | CodeFusion Studio skills, from the `adi-codefusion-studio` marketplace (`analogdevicesinc/codefusion-studio`) | Needs CodeFusion Studio 2.4.0 or newer ([debug ADI boards](debug-adi-boards-from-wsl.md)) |
| `huggingface-skills` plugin | Hugging Face skills and its MCP server, from `claude-plugins-official` | Needs a one-time login |

Versions and the plugin list are under `claudeResearch` in `home/.chezmoidata/tools.yaml`.

## Enable it

1. Make sure `claude` and `uv` are installed.
2. Set the flag (see [Choose a profile and compose features](toggle-features.md)):

   ```toml
   [data.features]
   claudeResearch = true
   ```

3. Apply:

   ```bash
   chezmoi apply
   ```

The script skips what is already registered, so re-running is safe.

## Log in to Hugging Face

In Claude Code run `/mcp`, select the Hugging Face server and finish the browser login. Keep the write tools disabled in your Hugging Face MCP settings.

## Check

```bash
claude mcp get arxiv
claude plugin list
```

## Change a version

Edit `claudeResearch.arxivMcpVersion` in `tools.yaml` and apply. The script replaces the `arxiv` registration. Plugins are updated with `claude plugin update <id>`.

Turning the flag off does not remove anything. Use `claude mcp remove --scope user arxiv` and `claude plugin uninstall <id>`.
