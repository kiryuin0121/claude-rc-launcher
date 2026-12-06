<div align="center">

<img src="docs/images/banner.png" alt="CLAUDE RC banner" width="640">

# Claude RC Launcher

**A one-click, good-looking home for `claude remote-control` on Windows Terminal.**

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
![Platform: Windows](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D6)
![PowerShell 5.1 | 7](https://img.shields.io/badge/PowerShell-5.1%20%7C%207-5391FE)
![Unofficial](https://img.shields.io/badge/Anthropic-unofficial-lightgrey)

**English** | [日本語](README.ja.md) | [简体中文](README.zh-CN.md) | [한국어](README.ko.md)

</div>

---

## Overview

[Claude Code Remote Control](https://code.claude.com/docs) lets you drive a Claude Code session running on your PC from your phone or from a browser. The catch: it only works while the `claude remote-control` command keeps running in a terminal, and that terminal tab is easy to close by accident.

**Claude RC Launcher** gives that command a dedicated, easy-to-recognize home:

- its own Windows Terminal **profile and window**, so it never gets mixed up with your work tabs;
- a **desktop / taskbar shortcut** that opens the window, or brings it to the front if it is already running (it never starts a second copy);
- a Claude-flavored **look**: a dark warm color scheme, an orange cursor, a big `CLAUDE RC` banner with the little mascot, and a custom icon.

## Demo

<div align="center">
<img src="docs/images/screenshot.png" alt="Screenshot of the Claude Remote Control window" width="860">
</div>

> The user name, folder paths, session name and connection URL in the screenshot are masked with a mosaic.

## Features

- **Dedicated window & profile** – "Claude Remote Control" appears in the Windows Terminal new-tab menu.
- **Open-or-focus shortcut** – click once to start, click again to restore/raise the same window. Minimized windows are restored.
- **Safe to install** – the profile is added through Windows Terminal's [JSON fragment extensions](https://learn.microsoft.com/windows/terminal/json-fragment-extensions), so your own `settings.json` is not rewritten for it.
- **Clean uninstall** – one script removes everything it created.
- **Plain PowerShell** – no compiled binaries, no extra runtime; read every line before you run it.

## Requirements

| What | Notes |
| --- | --- |
| Windows 10 / 11 | Developed and tested on Windows 11 |
| [Windows Terminal](https://aka.ms/terminal) | Tested with 1.24 |
| [PowerShell 7](https://aka.ms/powershell) (recommended) | Falls back to Windows PowerShell 5.1 if `pwsh` is not found |
| [Claude Code](https://code.claude.com/docs) CLI | `claude` must be on your `PATH` and you must be logged in with a plan that includes Remote Control (tested with 2.1.x) |

## Installation

```powershell
git clone https://github.com/kiryuin0121/claude-rc-launcher.git
cd claude-rc-launcher
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

No `git`? Download the ZIP from the repository page, extract it, and run the last command inside the extracted folder.

Want to preview first? Add `-WhatIf` to see what would be changed without changing anything.

What the installer does:

1. Copies the scripts and icon to `%LOCALAPPDATA%\claude-rc-launcher`.
2. Writes a Windows Terminal fragment to `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\claude-rc-launcher\` (the profile and the `Claude RC` color scheme).
3. Creates a **Claude Remote Control** shortcut on your desktop.
4. Only if your `settings.json` has `"showTerminalTitleInTitlebar": false`, switches it to `true` and keeps a backup (`settings.json.claude-rc-backup`). The shortcut finds the window by its title, so this setting is needed. Skip with `-NoTitlebarPatch`.

If the new profile is not listed, fully quit and restart Windows Terminal once.

## Usage

- **From Windows Terminal:** open the new-tab drop-down and choose **Claude Remote Control**.
- **From the shortcut:** double-click **Claude Remote Control** on the desktop. Run it again later and it just brings the existing window forward.
- **Pin it to the taskbar:** right-click the desktop shortcut → *Show more options* → *Pin to taskbar*. Pin **the shortcut**, not the running window: pinning the running window pins Windows Terminal itself.

The first time, Claude Code asks you to confirm trust for the folder and to enable Remote Control. Answer `y`; then connect from the Claude mobile app or <https://claude.ai/code>.

## How it works

```
 desktop / taskbar shortcut
        │  powershell -WindowStyle Hidden -File open-claude-rc.ps1
        ▼
 window titled "Claude Remote Control" exists? ──yes──► restore + bring to front
        │ no
        ▼
 wt -w new -p {profile guid}   (profile comes from the fragment JSON)
        ▼
 pwsh -File rc-banner.ps1  ──►  draws the banner  ──►  claude remote-control
```

| File | Role |
| --- | --- |
| `install.ps1` / `uninstall.ps1` | Install / remove everything |
| `src/rc-banner.ps1` | Draws the banner, then runs `claude remote-control` |
| `src/open-claude-rc.ps1` | Opens the window or focuses the existing one |
| `assets/claude-rc.{ico,png}` | Icon for the shortcut and the profile |

## Customization

Installed files live in `%LOCALAPPDATA%\claude-rc-launcher` (re-running `install.ps1` overwrites them).

- **Banner / tagline:** edit `rc-banner.ps1`. The big letters are plain text blocks, so you can replace them with any text rendered in a figlet-style font.
- **Extra `claude remote-control` options:** edit the last line of `rc-banner.ps1` (for example `claude remote-control --name "Home PC"`). See `claude remote-control --help`.
- **Colors, cursor, starting folder:** edit `claude-rc.json` in the fragment folder above, then restart Windows Terminal. Setting `startingDirectory` to a project folder (instead of your home folder) also stops Claude Code from asking for trust on every run, because it never saves trust for the home directory.
- **Icon:** replace the two files in `assets/` before installing.

## Uninstall

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

This removes the fragment, the install folder and the desktop shortcut. Unpin the taskbar shortcut by hand. If the installer changed your title setting, the backup file stays next to `settings.json` in case you want to restore it.

## Troubleshooting

<details>
<summary>Clicking the pinned icon does nothing</summary>

- Make sure you pinned the **shortcut** (see *Usage*), not the running Windows Terminal window.
- The shortcut finds the window by its title, which requires `"showTerminalTitleInTitlebar": true` in Windows Terminal's `settings.json`. Re-run `install.ps1` (without `-NoTitlebarPatch`) or set it yourself.
</details>

<details>
<summary>The profile is not in the new-tab menu</summary>

Quit every Windows Terminal window and start it again. Fragments are read when Windows Terminal loads its settings.
</details>

<details>
<summary>The banner looks broken or misaligned</summary>

The big letters use block and box-drawing characters. Use a monospaced font that contains them, such as the default Cascadia Mono. Fonts that lack these glyphs, or draw them at double width (some pixel/dot fonts do), can distort the logo.
</details>

<details>
<summary>The taskbar icon is stale or generic</summary>

Unpin and pin the shortcut again. The button of the *running* window always shows the Windows Terminal icon; this is a Windows Terminal limitation.
</details>

<details>
<summary>"Trust this folder?" appears on every launch</summary>

The default working folder is your home directory, and Claude Code never saves trust there. Change `startingDirectory` in `claude-rc.json` to a project folder and answer `y` once.
</details>

## Contributing

Issues and pull requests are welcome. Please keep scripts compatible with Windows PowerShell 5.1 and PowerShell 7, and save them as UTF-8 **with BOM** (the banner contains non-ASCII characters). When adding screenshots, mask any personal information.

## Disclaimer

This is an **unofficial, community project**. It is not affiliated with, endorsed by, or sponsored by Anthropic. "Claude", "Claude Code" and the related names, logo and mascot are trademarks or property of Anthropic. The icon in `assets/` and the mascot drawn in the banner are derived from Anthropic's artwork and are provided for convenience; they are **not** covered by the MIT License. If you prefer not to use them, replace the files in `assets/` and the mascot lines in `src/rc-banner.ps1`. If you are a rights holder and want something removed, please open an issue.

## License

[MIT](LICENSE) for the scripts and documentation (see the scope note in the license file).

## Acknowledgements

- [Windows Terminal](https://github.com/microsoft/terminal) and its JSON fragment extensions.
- The big banner letters are rendered in the "ANSI Shadow" figlet-style block font.
