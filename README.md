# Cursor computer use (Windows desktop control)

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-ffdd00?style=flat&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/mrichardsons)

Wire [Windows-MCP](https://github.com/CursorTouch/Windows-MCP) into Cursor so a local agent can see and operate the **interactive Windows desktop**: screenshots, window lists, clicks, typing, and app control.

This repository is the **Cursor business path**:

- Cursor chat in **JetBrains Rider** over ACP
- **My Machines** self-hosted workers on the same Windows PC

Claude Desktop stays a separate personal setup. Do not drive the same desktop from Claude and Cursor at the same time.

## What this is

Cursor’s managed cloud agents run in a Cursor VM, not on your PC. Official first-party `--computer-use` on Windows is a CLI preview and is not the Rider path. Windows-MCP is a local stdio MCP server that runs in the logged-on user session and exposes desktop tools to Cursor.

```
Rider (Cursor ACP)  ──┐
                      ├──▶  Cursor agent  ──▶  %USERPROFILE%\.cursor\mcp.json
My Machines worker  ──┘                              │
                                                     ▼
                                          uvx windows-mcp serve
                                                     │
                                                     ▼
                                          Win32 / UI Automation / input
```

The MCP process must run as the interactive user. A Windows service in Session 0 cannot see the user’s GUI.

## Quick start

1. On the Windows PC, run the installer (installs `uv` if needed and merges `windows-desktop` into user `mcp.json`):

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\install-windows-mcp-cursor.ps1
   ```

2. Finish the one-time Cursor / Rider / worker steps in [docs/setup.md](docs/setup.md).
3. Smoke with observe-only tools first. See [docs/usage.md](docs/usage.md).

Placeholders only: copy [scripts/mcp.windows-desktop.example.json](scripts/mcp.windows-desktop.example.json) if you prefer to edit `mcp.json` by hand. Never commit a live `mcp.json`.

## Documentation

| Doc | Contents |
|---|---|
| [docs/setup.md](docs/setup.md) | Install, `mcp.json`, Rider ACP, CLI trust, My Machines restart |
| [docs/usage.md](docs/usage.md) | How to ask, observe-first smoke, allowlist, dual-stack rules |
| [docs/security.md](docs/security.md) | Approvals, kill switches, out-of-scope apps |
| [docs/plugin.md](docs/plugin.md) | Cursor plugin packaging (rules, skill, MCP) and what it does not replace |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Missing tools, slow first `uvx` launch, session affinity |

## Dual stack

| Client | Role |
|---|---|
| Claude Desktop + Windows-MCP | Personal. This repo does not change that config. |
| Cursor + `windows-desktop` | Business path documented here (Rider ACP and My Machines). |

Prefer one computer-use client on the desktop at a time.

## Plugin

This repo is also a Cursor plugin (`.cursor-plugin/plugin.json`) that bundles:

- MCP: `uvx windows-mcp serve` as `windows-desktop`
- A safety rule
- A “how to ask” skill
- An observe-only screenshot command

**Rider ACP still needs user or project `mcp.json`**, JetBrains **Pass custom MCP servers**, and Cursor CLI MCP trust. The plugin does not replace those steps. Details: [docs/plugin.md](docs/plugin.md).

## Safety

Desktop control is equivalent to giving the agent a keyboard and eyes on the PC. Keep confirmation on click, type, and destructive tools. Allowlist observe tools if you want. Know the kill switches in [docs/security.md](docs/security.md).

Out of scope until proven: UAC / elevated prompts, banking apps, anti-cheat.

## Upstream

- [Windows-MCP](https://github.com/CursorTouch/Windows-MCP) (community MCP; this repo does not fork it)
- [Cursor MCP](https://cursor.com/docs/mcp)
- [JetBrains ACP](https://cursor.com/docs/integrations/jetbrains)
- [My Machines](https://cursor.com/docs/cloud-agent/self-hosted/my-machines)

## Support

If you find this useful, you can [buy me a coffee](https://buymeacoffee.com/mrichardsons) ☕

## License

MIT. See [LICENSE](LICENSE).
