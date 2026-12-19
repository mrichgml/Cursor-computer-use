# Setup

Install Windows-MCP on a Windows PC and expose it to Cursor as the stdio server `windows-desktop`.

This guide is generalized. Replace `YOUR_USER` and project paths with your own. Do not copy tokens or live `mcp.json` files into git.

## Requirements

- Windows with an **interactive logged-on session** when desktop control is needed
- Cursor CLI (`agent`) for MCP trust (required for Rider ACP today)
- Network access on first `uvx windows-mcp` run (package download)
- Python is provided by Windows-MCP via `uv` / `uvx` (the proven install used `uv` 0.13.x and PyPI `windows-mcp` 0.9.x, server about 4.2.x, 21 tools)

Keep stdio. Do not publish an HTTP/SSE desktop server on a LAN port.

## 1. Install `uv` and merge `mcp.json`

From a clone of this repo:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-windows-mcp-cursor.ps1
```

Useful switches:

| Switch | Effect |
|---|---|
| `-WhatIf` | Show actions without installing or writing files |
| `-SkipUvInstall` | Fail if `uv` is missing instead of running the Astral installer |
| `-SkipSmoke` | Skip `uvx windows-mcp --help` |

The script:

- Installs `uv` to `%USERPROFILE%\.local\bin` when missing
- Prefers the **absolute** `uvx.exe` path so Rider and the My Machines worker do not depend on PATH
- Merges `windows-desktop` into `%USERPROFILE%\.cursor\mcp.json` and **keeps** any other servers already in that file
- Writes a timestamped backup next to `mcp.json`
- Does **not** print the merged file (it may contain other servers’ credentials)
- Does **not** change Claude Desktop config
- Does **not** install a Windows service (`windows-mcp install` is skipped; stdio in the user session is the intended mode)

Manual equivalent: copy [../scripts/mcp.windows-desktop.example.json](../scripts/mcp.windows-desktop.example.json), replace `YOUR_USER`, and merge the `windows-desktop` object into existing `mcpServers`. If the file already has other servers, keep them. Ensure the JSON is valid (a missing comma between server objects is a common merge error).

Example shape (placeholders only):

```json
{
  "mcpServers": {
    "windows-desktop": {
      "command": "C:\\Users\\YOUR_USER\\.local\\bin\\uvx.exe",
      "args": ["windows-mcp", "serve"]
    }
  }
}
```

User-level `%USERPROFILE%\.cursor\mcp.json` is the right place when every project and the self-hosted worker should see the same tools. A project `.cursor\mcp.json` works for a single repo.

## 2. Rider (Cursor ACP)

JetBrains AI Chat does not fully unlock Cursor MCP by itself.

1. Open **Rider**.
2. **File → Settings** (`Ctrl+Alt+S`).
3. **Tools → AI Assistant → Agents**.
4. Enable **Pass custom MCP servers**.
5. Leave **Pass IntelliJ MCP server** as you prefer. It is not required for `windows-desktop`.
6. Apply, then select **Cursor** as the AI Chat agent.

Menu labels can vary slightly by Rider / AI Assistant version. Official help: [JetBrains ACP](https://www.jetbrains.com/help/ai-assistant/acp.html).

### CLI trust (required)

From a project root:

```powershell
cd C:\path\to\your-project
agent
```

Approve / trust MCP servers, including `windows-desktop`, when prompted. Then restart Rider AI Chat or reselect Cursor.

Non-interactive checks:

```powershell
agent mcp list
agent mcp list-tools windows-desktop
```

Expect `windows-desktop` ready. Tool count depends on the Windows-MCP version (21 tools on the proven 4.2.x server).

Forum confirmation that CLI approval unlocks MCP in JetBrains: [MCP tools not available in IntelliJ](https://forum.cursor.com/t/mcp-tools-not-available-to-agent-in-intellij-idea-integration/153836).

Team MCP from the Cursor dashboard is not available in ACP. Use local `mcp.json`.

## 3. Observe allowlist (optional)

Decision used on the proven setup: auto-run observe tools; confirm input and destructive tools.

| Allowlist (auto-run) | Confirm (default) |
|---|---|
| `Screenshot`, `Snapshot`, `DisplayInventory`, `ControlStatus` | `Click`, `Type`, `Move`, `Scroll`, `Shortcut` |
| `Wait`, `WaitFor` (optional) | `App`, `MultiSelect`, `MultiEdit` |
| | `PowerShell`, `FileSystem`, `Registry`, `Process`, `Clipboard`, `Notification`, `Scrape` |

The UI may prefix the server name (`windows-desktop:Screenshot`). Plugin installs may prefix `plugin-…`.

CLI Run Mode allowlists live in `%USERPROFILE%\.cursor\cli-config.json`. Add entries only after you have a backup of that file. Exact schema follows your Cursor CLI version; treat the table above as the policy, not as a dump of a live config.

## 4. My Machines worker

The worker must run as the same interactive Windows user that owns `%USERPROFILE%\.cursor\mcp.json`. Self-hosted workers load command/loopback MCP servers from that home config when `home_cursor_config` is enabled.

After any `mcp.json` change:

1. Stop the running worker (`Ctrl+C` in the terminal that started it).
2. Start it again from the project root you use for that machine:

   ```powershell
   agent worker start
   ```

3. Confirm the machine is connected at [cursor.com/agents](https://cursor.com/agents).
4. Optional: worker logs should show stdio server `windows-desktop`.

Do not restart a worker that is still needed for an in-flight cloud agent.

## 5. First smoke (observe only)

In Rider AI Chat (Cursor) or from a cloud agent on that machine:

> Take a desktop screenshot via windows-desktop — do not click or type.

Approve the tool if prompted. Then try `Snapshot` / `DisplayInventory` only. Full smoke is in [usage.md](usage.md).

## 6. Cursor plugin (optional)

See [plugin.md](plugin.md). Installing the plugin can add rules, a skill, and a plugin MCP entry on surfaces that load plugins. Rider ACP still depends on `mcp.json` plus the steps in this guide.

## Claude Desktop

Leave Claude Desktop’s Windows-MCP config unchanged. Cursor setup is additive. See [usage.md](usage.md) for the dual-stack operating rule.

## Official Windows computer-use preview

Cursor CLI on Windows may accept `agent worker --computer-use` when `CURSOR_AGENT_WINDOWS_COMPUTER_USE_PREVIEW=1`. That path is a preview for My Machines workers. It does not replace Windows-MCP for Rider ACP. Revisit it only if you can restart the worker with the preview env and a logged-in CLI (`agent worker debug`). Until then, stay on Windows-MCP.

```powershell
$env:CURSOR_AGENT_WINDOWS_COMPUTER_USE_PREVIEW = "1"
agent worker --computer-use start
agent worker debug
```
