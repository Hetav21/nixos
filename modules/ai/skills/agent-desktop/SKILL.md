---
name: agent-desktop
description: Operate native desktop apps with the agent-desktop CLI. Use when a task needs to open, read, click or type in a desktop app, control a window, or test a GUI on Linux or, from WSL, on the Windows desktop. For web pages alone, prefer agent-browser.
---

# agent-desktop

Before the first command, read the guides built into the installed version. The markdown is in `data.content`:

```bash
agent-desktop skills get desktop    # observe, act, verify workflow
agent-desktop skills get platform   # what differs on this OS
```

## When to use `--headed`

The built-in guide says to use `--headed` only when the user asks. The user has already allowed it on this machine for the cases below, and it is chosen per command.

- **Without it (default):** launching, reading, and clicking elements. On native Wayland windows `--headed click <ref>` is refused with `display_mapping`, while the same click without it works.
- **With it:** `type` in web text fields, `press`, and mouse commands. These use the real keyboard and mouse, so send them only when the target window is the right one.

```bash
agent-desktop click '@s8f3k2p9:e12'
agent-desktop --headed type '@s8f3k2p9:e4' "text"
```

To submit, send Enter with `press` after typing. A newline inside `type` can change the page mid-command, which reports `TEXT_DROPPED` even though the text arrived.

Launch Chromium and Electron apps with `--arg=--force-renderer-accessibility` so their contents are readable.

## Platform notes

- **Hyprland:** to focus, move or resize windows, use `hyprctl`. If `press --app` is refused, focus the window and use `press` without `--app`.
- **WSL:** the command runs the Windows build and controls Windows apps, not WSLg ones. Convert file path arguments with `wslpath -w`. It needs a WSL session started from the signed-in Windows desktop.
