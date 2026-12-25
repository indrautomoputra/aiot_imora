function Install-WinUtilAISkill {
    <#
    .SYNOPSIS
        Installs agent skills for every AI coding tool found on this PC

    .DESCRIPTION
        The "skills" CLI (https://github.com/vercel-labs/skills) detects Claude Code, Codex,
        Cursor and others and puts the skill where each one reads it. It needs Node.js and Git,
        which are installed first when missing.

    .PARAMETER Source
        GitHub repository that holds the skills, as owner/repo, or the domain of a site that hosts them

    .PARAMETER Skill
        Names of the skills to install. Defaults to every skill in the repository.
    #>
    param(
        [Parameter(Mandatory)]
        [string]$Source,

        [string[]]$Skill = "*"
    )

    # npx.cmd hands its arguments to cmd.exe, and the names can come from a public catalogue
    if ($Source -notmatch '^[A-Za-z0-9_][A-Za-z0-9_.-]*(/[A-Za-z0-9_.-]+)?\z') {
        throw "Refused skill source '$Source': it is not owner/repo or a domain."
    }
    foreach ($name in $Skill) {
        if ($name -ne "*" -and $name -notmatch '^[A-Za-z0-9_][A-Za-z0-9_ .:-]*\z') {
            throw "Refused skill name '$name': it contains unexpected characters."
        }
    }

    # With no tool to detect, the CLI writes to the folders of all 70+ tools it knows.
    # shortcut: only common tools are listed, add a folder when a user of another one is refused
    $toolFolders = ".claude", ".codex", ".cursor", ".gemini", ".copilot", ".codeium\windsurf", ".config\opencode", ".cline", ".kiro", ".qwen", ".roo", ".trae", ".continue"
    if (-not ($toolFolders | Where-Object { Test-Path -LiteralPath (Join-Path $env:USERPROFILE $_) })) {
        throw "No AI coding tool found. Install Claude Code, Codex, Cursor or another one, open it once, then try again."
    }

    $testNode = {
        (Get-Command npx.cmd -ErrorAction SilentlyContinue) -and
            ((& node --version) -replace '^v' -as [version]) -ge [version]"22.20"
    }

    $missing = @(
        if (-not (& $testNode)) { "OpenJS.NodeJS.LTS" }
        if (-not (Get-Command git -ErrorAction SilentlyContinue)) { "Git.Git" }
    )
    if ($missing) {
        Step-WinUtilJob -Status "Installing $($missing -join ', ')" -State "Indeterminate"
        Install-WinUtilWinget
        Complete-WinUtilPackageRun -Action "Install" -Results @(Install-WinUtilProgramWinget -Action "Install" -Programs $missing)

        # The installers extend PATH for new processes, which this one is not
        $env:PATH = @($env:PATH, [Environment]::GetEnvironmentVariable("Path", "Machine"), [Environment]::GetEnvironmentVariable("Path", "User")) -join ";"
        if (-not (& $testNode)) {
            throw "Node.js 22.20 or newer is required, but an older version is still the one on PATH."
        }
    }

    Step-WinUtilJob -Status "Installing skills from $Source" -State "Indeterminate"
    Write-WinUtilLog -Component "Skill" -Message "Installing skills from ${Source}: $($Skill -join ', ')"

    $location = if ($Source -like "*/*") { $Source } else { "https://$Source" }
    $names = $Skill | ForEach-Object { if ($_ -like "* *") { "`"$_`"" } else { $_ } }
    $arguments = @("--yes", "skills@1", "add", $location, "--global", "--yes", "--skill") + $names
    $process = Start-Process -FilePath npx.cmd -ArgumentList $arguments -WorkingDirectory $env:USERPROFILE -NoNewWindow -Wait -PassThru
    if ($process.ExitCode -ne 0) {
        throw "Installing skills from $Source failed with exit code $($process.ExitCode). See the console for the reason."
    }

    Write-WinUtilLog -Component "Skill" -Message "Installed skills from $Source"
}
