# Blood Browser for Antigravity

An Antigravity plugin that packages [Blood Browser](https://github.com/context-dot-dev/blood-browser) — a lightweight **~26 MB headless browser** written from scratch with **no Chromium** — as a plug-and-play MCP server with routing rules and a workflow skill.

Clone, run `./install.sh`, restart Antigravity, and you're done — **no manual `mcp_config.json` editing required**.

## Why Use It?

| Task | Blood Browser MCP | Built-in `browser` subagent |
| :--- | :--- | :--- |
| Reading docs, blogs, changelogs | **Best** (instant Markdown, ~18 MB RAM) | Slower (spawns Chromium subagent) |
| Public SPAs (text, links, tables) | **Best** (`goto` → `markdown` / `extract`) | Good, heavier |
| Structured extraction & form checks | **Best** (`tree`, `elements`, `structured_data`) | Good |
| WebGL / 3D scenes & canvas QA | Not ideal | **Best** |
| Logged-in sessions & video/audio | Not ideal | **Best** |
| Cloudflare / anti-bot gated pages | Blocked | Better compatibility (never bypass gates) |

## Safe-Default Security Design

This plugin deliberately uses a **safe default** launcher:

- **No silent auto-downloads at runtime:** `mcp_config.json` never runs `curl | sh` behind your back when Antigravity starts. It only searches `PATH`, `~/.local/bin/blood-browser`, and `/usr/local/bin/blood-browser`, and fails with a clear install command if missing.
- **Explicit binary install:** Running `./install.sh` calls the official upstream installer with SHA-256 checksum verification and `--update-mode off`.
- **Sandboxed defaults:** Launches `blood-browser mcp` with local file access and private network access **off** by default.
- **Untrusted data guardrails:** Included `rules/AGENTS.md` and `skills/blood-browser/SKILL.md` instruct agents to treat page output as untrusted data and confirm side effects.

## Prerequisites

- **macOS (Apple Silicon, macOS 15+)** or **Linux (`x86_64` with AVX2 / `arm64` with Armv8.2)** — see [upstream releases](https://github.com/context-dot-dev/blood-browser/releases) for full compatibility.
- **Antigravity**

## Installation

### Recommended (One-Step Plugin + Binary)

```sh
git clone https://github.com/omijh/antigravity-blood-browser.git
cd antigravity-blood-browser
chmod +x install.sh
./install.sh
```

Then restart or reload Antigravity. You’ll see **Blood Browser** under **Plugins → Installed**, with all **24 MCP tools** ready:

`goto`, `search`, `markdown`, `html`, `screenshot`, `links`, `tree`, `elements`, `forms`, `structured_data`, `find`, `click`, `hover`, `fill`, `select`, `check`, `press`, `scroll`, `wait`, `extract`, `evaluate`, `cookies`, `tabs`, `upload`

### Manual Install (If You Already Have `blood-browser`)

```sh
git clone https://github.com/omijh/antigravity-blood-browser.git ~/.gemini/config/plugins/blood-browser
```

Or pass `--skip-binary` to `./install.sh`.

### Migrating From a Standalone `mcp_config.json` Entry

If you previously added `blood-browser` directly inside `~/.gemini/config/mcp_config.json`, remove that entry after installing this plugin so you don't register two duplicate MCP servers with the same name. Note that once owned by the plugin, disabling the plugin also disables the MCP server.

## Usage

Once enabled, just ask Antigravity naturally:
- *"Fetch clean Markdown from https://example.com with Blood Browser"*
- *"List all links and structured data on this page using Blood Browser"*
- *"Check whether Blood Browser is installed and working properly"*

## Uninstall

1. Disable or uninstall **Blood Browser** from Antigravity's **Plugins → Installed** page (or delete `~/.gemini/config/plugins/blood-browser`).
2. *(Optional)* Remove the native binary:
   ```sh
   rm -f ~/.local/bin/blood-browser ~/.local/bin/.blood-browser-installer
   ```

## Credits

- Upstream browser: [context-dot-dev/blood-browser](https://github.com/context-dot-dev/blood-browser)
- Plugin layout modeled after [omijh/antigravity-tokeneconomizer](https://github.com/omijh/antigravity-tokeneconomizer)

## License

MIT — see [LICENSE](LICENSE).
