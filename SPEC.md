# SPEC.md

Project contract for WinUtil — what the project is, how it's built, and how it runs. Written for anyone, human or AI, who needs to understand the project itself.

`AGENTS.md` in the repository root points here for these facts, and separately covers how an agent should behave while working in this repo. This file does not change based on who's reading it.

## Project Context

WinUtil is a Windows PowerShell utility with a WPF interface. The repository is maintained as modular source, but the distributed artifact is one compiled PowerShell script.

### Stack

- Language: Windows PowerShell / PowerShell.
- UI: WPF via `xaml/inputXML.xaml`.
- Configuration: JSON files under `config/`.
- Tests: Pester tests under `pester/`.
- Lint: PowerShell Script Analyzer with settings in `lint/PSScriptAnalyser.ps1`.
- Release artifact: generated root `aiot-imora.ps1`.

### Repository Layout

- `Compile.ps1`: build script that creates `aiot-imora.ps1`.
- `scripts/start.ps1`: startup/bootstrap segment used at the beginning of the compiled script.
- `scripts/main.ps1`: main entrypoint appended at the end of the compiled script.
- `functions/public/`: public/UI-facing PowerShell functions.
- `functions/private/`: internal helper PowerShell functions.
- `config/`: JSON configuration consumed at compile time and embedded into `$sync.configs`.
- `xaml/inputXML.xaml`: WPF UI markup embedded into the compiled script.
- `tools/autounattend.xml`: unattended setup XML embedded for Windows ISO workflows.
- `pester/`: Pester tests for config and function checks.
- `lint/PSScriptAnalyser.ps1`: PowerShell Script Analyzer settings.
- `aiot-imora.ps1`: ignored generated build artifact.

## Goals

- Provide a single-script Windows utility that can be launched from PowerShell.
- Keep development modular enough for contributors to work on functions, config, UI, docs, and tooling independently.
- Make install, tweak, feature, repair, update, and ISO workflows discoverable from the WPF UI.
- Keep common lists and options declarative in JSON config where possible.
- Preserve a repeatable compile process so local builds and GitHub Actions builds produce the distributable script from the same inputs.

## Non-Goals

- `aiot-imora.ps1` is not hand-maintained.
- The project is not structured as a PowerShell module at runtime.
- The GUI is not a separate packaged desktop application in this repository's normal release path.
- Generated files should not be reviewed as source changes.

## Build Model

`Compile.ps1` combines the repository sources into `aiot-imora.ps1` in this order:

1. Read `scripts/start.ps1` and replace `#{replaceme}` with the current `yy.MM.dd` build date.
2. Append every file under `functions/` recursively.
3. Convert each `config/*.json` file into embedded `$sync.configs` objects.
4. Special-case `config/applications.json` so keys receive the `WPFInstall` prefix in compiled config.
5. Embed `xaml/inputXML.xaml` into `$inputXML`.
6. Embed `tools/autounattend.xml` into `$WinUtilAutounattendXml`.
7. Append `scripts/main.ps1`.
8. Write the result to root `aiot-imora.ps1`.

Because the final script is concatenated, code cannot rely on runtime module imports or source-relative dot-sourcing unless the compiled script will also contain the required code/data.

## Runtime Model

- WinUtil runs in PowerShell on Windows and uses WPF for the UI.
- Shared mutable state is stored in `$sync`, including configs, UI element references, runspace state, selections, and progress.
- Long-running operations use runspaces or existing async patterns so the UI remains responsive.
- User actions that opt into the job queue run one at a time with their selected inputs. Queued work can be reordered or cancelled, pauses during close confirmation, and is discarded when the window closes. ISO and USB jobs still refuse to queue.
- UI updates from background work are dispatched back to the WPF UI thread.
- Every runspace logs to the timestamped `%LocalAppData%\aiot-imora\logs` session file through `Write-WinUtilLog`, which shares one writer through `$sync`. Job output and the UI runspace's warnings, errors and `Write-Host` output are collected into it; console-only output such as banners and progress uses `Write-WinUtilHost`.
- Declarative features such as apps, tweaks, presets, DNS providers, and navigation stay in `config/*.json` unless code is required.

## UI And Event Contract

- UI layout lives in `xaml/inputXML.xaml`.
- Named WPF controls are discovered and stored in `$sync`.
- Maximized window content is inset to the current monitor work area by `Update-WinUtilWindowInsets`, using native bounds converted to WPF units. Interface events coalesce updates on the dispatcher after window or DPI changes.
- Button/action wiring follows a naming convention: an element named like `WPFThingButton` maps to a function named like `Invoke-WPFThingButton`.

## Configuration Contract

- Config files must remain valid JSON and compile cleanly through `ConvertFrom-Json`.
- `config/dns.json` opts unfiltered providers into Fastest selection with `BenchmarkEligible: true`; missing or false values exclude a provider from the TCP latency benchmark.
- `config/applications.json` defines installable applications; each entry includes the fields expected by tests and UI code, such as package manager IDs, category, display content, description, and link.
- `config/icons/<key>.png` holds one 48x48 icon per application, named after its key in `config/applications.json` (without the `WPFInstall` prefix). `Compile.ps1` embeds the folder as `$sync.configs.icons`, and the Install tab draws the icons without any network access (`Get-WinUtilAppIcon`); an app with no icon file falls back to the online favicon lookup. Add or replace one with `tools/New-WinUtilIcon.ps1`; a Pester test requires an icon of at most 8 KB for every application.
- `config/tweaks.json` defines Windows tweaks; registry and service changes include original values or original states when applicable so undo workflows can restore user systems.
- AI coding skills are `config/feature.json` buttons in the `AI Coding Skills` category. Their `InvokeScript` calls `Install-WinUtilAISkill` with a GitHub repository; the `skills` CLI it runs detects the installed AI tools. MCP servers with their own installer, such as codebase-memory-mcp, get their own function. `WPFPanelSkillsSh` opens `Show-WinUtilSkillBrowser`, which searches the skills.sh catalogue and queues one `Install-WinUtilAISkill` job per chosen source.
- Preset and navigation files reference valid config keys. Renaming a config key requires updating all presets, UI references, and code paths together.

## Safety Requirements

- Registry, service, package manager, Windows Update, AppX removal, and ISO operations affect the host system and are treated as high-risk.
- Tweak changes include undo metadata when the schema supports it, so changes stay reversible.
- ISO workflows never modify the user's original ISO file; they work on copied/mounted content.

## Testing And CI

- `.\Compile.ps1` verifies the compiler can generate `aiot-imora.ps1`.
- `.\Compile.ps1 -Run` compiles and launches the generated utility for manual GUI verification.
- Pester 6.2.0 runs the suite under `pester/*.Tests.ps1`. GitHub Actions (`unittests.yaml`) installs Pester 6.2.0 fresh and runs with `-CI`, which produces `testResults.xml` and exits non-zero on failure.
- GitHub Actions also runs PowerShell Script Analyzer with `lint/PSScriptAnalyser.ps1` on every push.
- `unittests.yaml` runs on pushes and pull requests, including contributor forks, covering Pester, Script Analyzer.
- The generated `aiot-imora.ps1` may appear locally after compile. It remains ignored build output (see root `.gitignore`) and must not be committed.

## Release Artifact

GitHub Actions is responsible for producing the release `aiot-imora.ps1` from repository sources. A release is considered valid only if the generated script came from the compile process, not from direct manual edits to `aiot-imora.ps1`.
