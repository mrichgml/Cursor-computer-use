# Cursor plugin packaging

Current Cursor plugin format can bundle **MCP + rules + skills** (and commands). This repository is a single Cursor plugin:

| Path | Role |
|---|---|
| `.cursor-plugin/plugin.json` | Manifest (`cursor-computer-use`) |
| `mcp.json` | Plugin MCP: `uvx windows-mcp serve` as `windows-desktop` |
| `rules/windows-desktop-safety.mdc` | Always-on safety guidance |
| `skills/windows-desktop-control/SKILL.md` | How to ask / how to act |
| `commands/desktop-screenshot.md` | Observe-only screenshot command |

The plugin `mcp.json` uses `uvx` on PATH and contains no tokens. For Rider and My Machines, the installer still writes an **absolute** `uvx.exe` path into user `mcp.json`, which is the proven launch method.

## What the plugin does not replace

| Surface | Plugin enough? | Still required |
|---|---|---|
| Cursor IDE / CLI that load plugins | Rules, skill, and plugin MCP can load | Windows + `uvx`; approvals |
| Self-hosted My Machines worker | Local plugins can run **stdio** MCP when local plugin imports are allowed | Worker on the Windows user session; restart after config changes; home `mcp.json` remains the documented worker path |
| JetBrains Rider ACP | **No** | `%USERPROFILE%\.cursor\mcp.json` (or project `.cursor\mcp.json`), **Pass custom MCP servers**, CLI `agent` MCP trust |
| Cursor-managed cloud VM | **No** for local desktop control | Wrong machine |

ACP docs describe MCP from project- or user-level `.cursor/mcp.json`. Team dashboard MCP is unsupported in ACP. Do not assume plugin install unlocks Rider.

## Avoid two copies of Windows-MCP

If both user `mcp.json` and the plugin define a Windows desktop server, Cursor may start two processes that fight for the GUI. Pick one launch path per surface:

- **Rider + My Machines (recommended):** installer / user `mcp.json`. Disable plugin MCP if it also appears.
- **Plugin-only experiment on Cursor desktop:** plugin MCP, and omit or disable the user `windows-desktop` entry.

## Install locally (Cursor)

1. Copy or clone this repo to `%USERPROFILE%\.cursor\plugins\local\cursor-computer-use` (or the path your Cursor build documents for local plugins).
2. Reload Cursor.
3. Confirm the rule, skill, and MCP server in Customize.
4. On Windows, ensure `uvx` is on PATH **or** keep using the absolute path in user `mcp.json` instead of plugin MCP.

Marketplace publication is optional and separate from this repo. This packaging is for git install and local plugin load.

## Remaining work

- Confirm plugin MCP on the exact Rider ACP build you use (expected: still ignored; keep `mcp.json`).
- Confirm My Machines loads plugin stdio MCP without home `mcp.json` (docs say workers can run local plugin stdio servers; home `mcp.json` is still the proven path).
- Marketplace listing, logo, and review — not done in this packaging.
- First-party Windows `--computer-use` preview — tracked in [setup.md](setup.md), not bundled here.
