# Troubleshooting

| Symptom | Check |
|---|---|
| No MCP tools in Rider | **Pass custom MCP servers**; CLI `agent` trust; restart AI Chat; `windows-desktop` present in `%USERPROFILE%\.cursor\mcp.json` |
| `agent mcp list` does not show the server | JSON valid; user vs project `mcp.json`; restart the CLI session |
| Server fails to start | Absolute `uvx.exe` path; `%USERPROFILE%\.local\bin\uvx.exe` exists; first `uvx` run can be slow — retry once |
| Worker ignores new MCP | Restart the My Machines worker after `mcp.json` changes |
| Screenshots empty / wrong session | Agent or worker must run as the interactive logged-on user, not Session 0 |
| Clicks miss | `DisplayInventory` + `Screenshot`; prefer `Snapshot` / UIA names |
| Mouse fights the agent | Another computer-use client (for example Claude Desktop) is active; stop one; use the takeover hotkey |
| Plugin and user MCP both start | Disable one `windows-desktop` (see [plugin.md](plugin.md)) |
| Tools missing in Cursor desktop after plugin install | Reload window; local plugin imports allowed; `uvx` on PATH |
| `uvx` not found | Open a new shell; add `%USERPROFILE%\.local\bin` to PATH; or use the absolute path in `mcp.json` |

## CLI checks

```powershell
agent mcp list
agent mcp list-tools windows-desktop
```

## Rollback

Restore the timestamped backup the installer wrote next to `mcp.json`, for example:

```powershell
Copy-Item "$env:USERPROFILE\.cursor\mcp.json.bak-windows-desktop-YYYYMMDD-HHMMSS" "$env:USERPROFILE\.cursor\mcp.json" -Force
```

Then restart Rider chat and the My Machines worker.

To remove only this server, delete the `windows-desktop` key and keep other `mcpServers` entries.
