# Security

Desktop MCP is high privilege. Treat it like handing the agent a keyboard, mouse, and screen on that Windows account.

## Approvals

- Keep confirmation on for click, type, shortcuts, app launch, clipboard, process, filesystem, registry, and PowerShell.
- Optionally allowlist observe tools: `Screenshot`, `Snapshot`, `DisplayInventory`, `ControlStatus`.
- Tighten allowlists from real usage. Do not allowlist input tools until you trust the workflow.

## Secrets

- Do not commit live `%USERPROFILE%\.cursor\mcp.json`, tokens, or backup copies of that file.
- This repository’s examples use `YOUR_USER` and contain no credentials.
- Other MCP servers in your real `mcp.json` stay on the machine. The installer preserves them and does not print the merged file.
- Never put credentials in a prompt that the agent might type into a GUI.

## Transport

- Prefer **stdio** (no listening port).
- If you ever use HTTP/SSE for debugging, bind `127.0.0.1` only.

## Session affinity

The MCP server must run in the interactive desktop session. Session 0 / non-interactive services will not see the user’s windows. Prefer stdio spawned by Cursor or the My Machines worker under the logged-on user.

## Kill switches

| Action | How |
|---|---|
| Stop current AI input | Firm mouse move, or Windows-MCP takeover hotkey (`Ctrl+Alt+Shift+Backspace` on the proven setup) |
| Hand the desktop back | `ControlStatus` with release, if the tool is available |
| Disable in Cursor | Toggle off `windows-desktop` (and any plugin MCP with the same role) |
| Stop the process | End `uvx` / `windows-mcp` |
| Remove config | Delete the `windows-desktop` entry from `mcp.json`, restore your backup, restart the agent and worker |
| Hard stop | Lock the workstation |

## Out of scope

- UAC and the secure desktop (elevate manually)
- Banking and other high-assurance apps
- Anti-cheat / anti-automation titles
- Unattended click/type while nobody is watching

## Audit

Keep MCP / agent logs. If you add hooks that log tool arguments, redact secrets.

## Enterprise

If your Cursor team uses MCP allowlists for desktop or cloud, add the `uvx windows-mcp serve` command pattern. ACP still uses local `mcp.json`.
