# Usage

Once `windows-desktop` is trusted and running, ask in natural language. The agent selects Windows-MCP tools; you approve according to Run Mode.

## Surfaces

| Surface | How you start | Notes |
|---|---|---|
| Rider AI Chat | Cursor as ACP agent | Needs Pass custom MCP, CLI trust, user/project `mcp.json` |
| Cursor desktop / CLI | Same machine, same `mcp.json` or plugin MCP | Plugin MCP uses `uvx` on PATH unless you override |
| My Machines | [cursor.com/agents](https://cursor.com/agents) on that worker | Restart the worker after MCP changes |

Managed Cursor cloud VMs are the wrong machine for this setup. Windows-MCP must run on **your** Windows desktop.

## How a turn works

1. You prompt (for example: “Open Notepad, type hello, screenshot”).
2. The agent plans and proposes MCP tool calls.
3. Approval UX asks allow-once / allow-always / reject, unless the tool is allowlisted.
4. Approved tools run in the local Windows-MCP process.
5. Screenshots can return as MCP images for the next step.

## Observe-first prompts

Start here after setup:

> Take a desktop screenshot via windows-desktop — do not click or type.

> List open windows with Snapshot. Do not click.

> Call DisplayInventory and ControlStatus only.

## Confirm-before-input smoke

Only when you are at the keyboard:

1. `Screenshot` — describe the active window.
2. Confirm: open Notepad via `App`.
3. Confirm: `Type` a short harmless string.
4. `Screenshot` again.
5. Close Notepad (confirm).
6. `ControlStatus` / release if needed.

## Typical tools

Names come from Windows-MCP and can change with the package version. A 4.2.x server exposed:

`ControlStatus`, `App`, `DisplayInventory`, `PowerShell`, `FileSystem`, `Snapshot`, `Screenshot`, `Click`, `Type`, `Scroll`, `Move`, `Shortcut`, `Wait`, `WaitFor`, `Scrape`, `MultiSelect`, `MultiEdit`, `Clipboard`, `Process`, `Notification`, `Registry`.

Prefer `Snapshot` / UI Automation (click by name) over raw coordinates when the target is a normal Win32/UIA control.

High-impact tools (`PowerShell`, `FileSystem`, `Registry`, `Process`, `Clipboard`) can do more than GUI automation. Leave them on confirm.

## Dual-stack operating rules

- **Personal:** Claude Desktop + Windows-MCP (unchanged by this repo).
- **Business:** Cursor (Rider and/or My Machines) + `windows-desktop`.
- Drive the desktop from **one** computer-use client at a time so they do not fight for mouse and keyboard.

## Desktop ownership (Windows-MCP)

Windows-MCP control defaults to a relaxed policy. Takeover: firm mouse move, or `Ctrl+Alt+Shift+Backspace` (confirm against current Windows-MCP docs if the hotkey changes). Use `ControlStatus` and release when you need the desktop back.

If background use of the PC fights the agent, tighten Windows-MCP’s control policy (`balanced` / `strict`) per upstream docs.

## What to put in prompts

Say which server to use (`windows-desktop`), whether the turn is observe-only, and which app is in scope. Do not paste secrets into prompts that might be typed into a window.
