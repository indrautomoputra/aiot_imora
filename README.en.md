# AIOT IMORA

[![Latest release](https://img.shields.io/github/v/release/indrautomoputra/aiot_imora?label=release)](https://github.com/indrautomoputra/aiot_imora/releases/latest)
[![Windows 11](https://img.shields.io/badge/Windows-11-0078D4)](#quick-start)
[![MIT license](https://img.shields.io/github/license/indrautomoputra/aiot_imora?label=license)](LICENSE)
[![Stars](https://img.shields.io/github/stars/indrautomoputra/aiot_imora?label=stars)](https://github.com/indrautomoputra/aiot_imora)
[![Visits](https://hits.sh/github.com/indrautomoputra/aiot_imora.svg?label=visits)](https://hits.sh/github.com/indrautomoputra/aiot_imora/)

[Bahasa Indonesia](README.md) | **English**

**Set up a Windows 11 laptop from a single window.** Install apps, remove built-in apps, optimize Windows, control updates, and create bootable USBs. Free and open source.

- **One click:** a single profile applies the tweaks and installs its apps.
- **More than 240 apps:** installed through WinGet or Chocolatey.
- **A way back:** profiles create a restore point, and most tweaks can be undone.
- **Nothing to install:** one command in the terminal is enough.

| Light | Dark |
|---|---|
| ![Home, light theme](assets/preview/home-light.png) | ![Home, dark theme](assets/preview/home-dark.png) |

> [!NOTE]
> The app starts in Indonesian, as shown in the screenshots. Click the **ID** button at the top of the window to switch to English.

## Quick start

1. Right-click the Start button and choose **Terminal (Admin)** or **PowerShell (Admin)**.
2. Run this command:

   ```powershell
   irm https://imora.site/win | iex
   ```

3. On **Home**, choose the profile that suits you, or pick the apps yourself.

The command always runs the latest release. Administrator rights are required because the tool changes system settings.

## One-click profiles

Each profile creates a restore point, applies the standard tweaks, and then installs its apps automatically.

| Profile | Apps installed |
|---|---|
| **IM Office** (Information Management) | QGIS (LTR), JOSM, Power BI Desktop, Claude, Antigravity, Everything, Filee |
| **Personal Laptop** | Claude, Antigravity, Python 3, Everything, Filee, ArtCraft |

You can change the profiles in [config/preset.json](config/preset.json), under `KantorIM` and `Pribadi`.

## What's inside

| Menu | What it does |
|---|---|
| **Install apps** | Installs, updates, or removes many apps at once |
| **Built-in apps** | Removes the apps that come with Windows, or reinstalls them |
| **Tweaks** | Adjusts Windows privacy, performance, and appearance |
| **Config** | Turns on Windows features, fixes common problems, and installs AI skills |
| **Update Windows** | Defers, restores, or turns off updates |
| **Backup** | Backs up drivers, saves a PC profile, and checks disk health |
| **ISO & USB** | Creates bootable USBs and customizes Windows 11 ISOs |

### Install apps

| Light | Dark |
|---|---|
| ![Install apps, light theme](assets/preview/install-light.png) | ![Install apps, dark theme](assets/preview/install-dark.png) |

- Choose from more than 240 apps and install them all at once through **WinGet** or **Chocolatey**.
- Search with `Ctrl+F` or filter by category.
- A green corner on a card means the app is free and open source.

### Tweaks

- Start with **Standard**, **Minimal**, or **Advanced**, then adjust the checkboxes as needed.
- To revert tweaks, select them and click **Undo selected tweaks**.
- Widget removal, Disk Cleanup, and temporary file deletion cannot be undone with that button.

### Config

- **Windows features:** WSL, Hyper-V, Windows Sandbox, .NET Framework, and more.
- **Fixes:** network, Windows Update, WinGet, clock sync, and system files.
- **Shortcuts:** Control Panel, network connections, power options, and other classic panels.

### AI coding skills

Skills are extra instructions for AI tools, such as how to design an interface or write tests. You'll find them in the **Config** menu.

| Light | Dark |
|---|---|
| ![Skill search, light theme](assets/preview/skills-light.png) | ![Skill search, dark theme](assets/preview/skills-dark.png) |

- **Search skills.sh:** search the [skills.sh](https://skills.sh) catalog, select the skills you want, and install them together.
- **Quick buttons:** Ponytail, UI UX Pro Max, Codebase Memory MCP, Superpowers, Frontend Design, plus React and web guidelines.

Skills are installed into the AI tools found on your PC, such as Claude Code, Codex, and Cursor. Open your AI tool at least once before installing a skill. Node.js and Git are installed too if they are needed and missing.

> [!WARNING]
> Skills are made by third parties and run with your AI tool's permissions. Click a skill's name to check what it does before installing.

### Update Windows

| Option | Effect |
|---|---|
| **Safe and stable** (recommended) | Defers feature updates by 365 days and quality updates by 4 days. Drivers are not updated. |
| **Windows default** | Returns updates to the Windows settings. |
| **Turn off updates** | Your PC receives no security fixes while this option is active. |

### ISO & USB

- **Bootable USB:** for Windows, Ubuntu, Fedora, Debian, Linux Mint, and other systems.
- **Windows 11 ISO customization:** creates a customized ISO. The original ISO file is not changed.

> [!CAUTION]
> Writing to a USB drive erases everything on it. Make sure you have selected the right drive.

### Other settings

- Change the language (Indonesian or English), theme, and text size from the top of the window.
- Export your selections to a file and reuse them on another PC.
- Export a PC status report without changing anything.

## Running without a window

Apply a tweak preset directly from an admin terminal:

```powershell
& ([ScriptBlock]::Create((irm https://imora.site/win))) -Preset Standard
```

The options are `Standard`, `Minimal`, and `Advanced`. The IM Office and Personal Laptop profiles are only available on Home.

## If something goes wrong

1. Open the log folder by pasting `%LocalAppData%\aiot-imora\logs` into File Explorer.
2. Open a report in [Issues](https://github.com/indrautomoputra/aiot_imora/issues) and describe the steps you took.
3. Attach the latest log. Check it first and remove any personal information.

## Support this project

If AIOT IMORA helps you, give it a ⭐ on the [repo page](https://github.com/indrautomoputra/aiot_imora) so others can find it more easily. Send feature ideas through [Issues](https://github.com/indrautomoputra/aiot_imora/issues/new/choose).

## For developers

```powershell
.\Compile.ps1        # builds aiot-imora.ps1
.\Compile.ps1 -Run   # builds it, then opens the app
```

Edit the source files, not `aiot-imora.ps1`, because that file is generated. The project structure is described in [SPEC.md](SPEC.md), and [CONTRIBUTING.md](.github/CONTRIBUTING.md) explains how to contribute.

## License

Licensed under [MIT](LICENSE). Based on [WinUtil](https://github.com/ChrisTitusTech/winutil) by Chris Titus Tech.
