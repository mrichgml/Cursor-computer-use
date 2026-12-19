---
name: windows-desktop-control
description: Operate the local Windows desktop through Windows-MCP in Cursor. Use when the user asks to screenshot, list windows, click, type, or control apps on this PC from Rider, Cursor, or a My Machines worker.
---

# Windows desktop control

## When to use

- The user wants Cursor to see or operate the **local Windows GUI** (not a Cursor-managed cloud VM).
- Tools from `windows-desktop` / Windows-MCP are listed, or setup docs in this repo apply.

## Preconditions

1. The Windows user is logged on to an interactive session.
2. `uvx windows-mcp serve` can start (first launch may download packages).
3. For Rider ACP: **Pass custom MCP servers** is on, and MCP was trusted with Cursor CLI `agent`.
4. For My Machines: the worker was restarted after `mcp.json` changed.

If tools are missing, follow `docs/setup.md` and `docs/troubleshooting.md` instead of guessing.

## How to ask (and how to act)

Observe first:

- “Take a desktop screenshot via windows-desktop. Do not click or type.”
- “List open windows with Snapshot.”
- “Show displays with DisplayInventory.”

Then, only with confirmation:

- Open an app with `App`.
- Click with UI Automation / `Snapshot` names when possible; use coordinates only after a fresh screenshot.
- Type short, non-secret strings with `Type`.
- Re-screenshot to verify.

## Dual stack

Claude Desktop may already run Windows-MCP for personal use. This skill is the Cursor path. If the mouse fights the agent, stop and tell the user to close the other computer-use client.

## Kill switches

Remind the user: mouse takeover or `Ctrl+Alt+Shift+Backspace`; toggle off `windows-desktop`; end the `uvx` / `windows-mcp` process; lock the workstation.
