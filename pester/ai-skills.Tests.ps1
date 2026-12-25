#===========================================================================
# Tests - AI coding skills
#===========================================================================

BeforeAll {
    $repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
    . (Join-Path $repoRoot "functions\private\Install-WinUtilAISkill.ps1")
    . (Join-Path $repoRoot "functions\private\Install-WinUtilCodebaseMemory.ps1")
    . (Join-Path $repoRoot "functions\private\Search-WinUtilSkill.ps1")
    . (Join-Path $repoRoot "functions\private\Show-WinUtilSkillBrowser.ps1")

    function Step-WinUtilJob { param($Status, $State) }
    function Write-WinUtilLog { param($Message, $Level, $Component) }
    function Install-WinUtilWinget { }
    function Install-WinUtilProgramWinget { param($Action, $Programs) }
    function Complete-WinUtilPackageRun { param($Action, $Results) }
    function Start-WinUtilJob { param($Name, [switch]$QueueIfBusy, $Parameters, $ScriptBlock) }
    function node { $script:nodeVersion }
}

Describe "Install-WinUtilAISkill" {
    BeforeEach {
        $script:savedProfile = $env:USERPROFILE
        $script:savedPath = $env:PATH
        $env:USERPROFILE = Join-Path $TestDrive ([guid]::NewGuid())
        $null = New-Item -ItemType Directory -Path (Join-Path $env:USERPROFILE ".codex") -Force
        $script:nodeVersion = "v24.1.0"

        Mock Get-Command { [pscustomobject]@{ Name = $Name } } -ParameterFilter { $Name -in "npx.cmd", "git" }
        Mock Start-Process { [pscustomobject]@{ ExitCode = 0 } }
        Mock Install-WinUtilProgramWinget { }
    }

    AfterEach {
        $env:USERPROFILE = $script:savedProfile
        $env:PATH = $script:savedPath
    }

    It "installs the named skills for the detected tools" {
        Install-WinUtilAISkill -Source "owner/repo" -Skill "one", "two"

        Should -Invoke Start-Process -Times 1 -Exactly -ParameterFilter {
            $FilePath -eq "npx.cmd" -and ($ArgumentList -join " ") -eq "--yes skills@1 add owner/repo --global --yes --skill one two"
        }
        Should -Invoke Install-WinUtilProgramWinget -Times 0 -Exactly
    }

    It "quotes names with spaces and turns a domain into a URL" {
        Install-WinUtilAISkill -Source "docs.example.com" -Skill "hook development", "ckm:design"

        Should -Invoke Start-Process -Times 1 -Exactly -ParameterFilter {
            ($ArgumentList -join " ") -eq '--yes skills@1 add https://docs.example.com --global --yes --skill "hook development" ckm:design'
        }
    }

    It "refuses source '<Source>' with skill '<Skill>'" -TestCases @(
        @{ Source = "owner/repo&calc"; Skill = "one" }
        @{ Source = "--help"; Skill = "one" }
        @{ Source = "owner/repo"; Skill = 'one" & calc' }
        @{ Source = "owner/repo"; Skill = "%PATH%" }
        @{ Source = "owner/repo"; Skill = "one`n" }
        @{ Source = "owner/repo"; Skill = "--agent" }
    ) {
        param($Source, $Skill)

        { Install-WinUtilAISkill -Source $Source -Skill $Skill } | Should -Throw "Refused skill*"
        Should -Invoke Start-Process -Times 0 -Exactly
    }

    It "changes nothing when no AI coding tool is installed" {
        Remove-Item -LiteralPath (Join-Path $env:USERPROFILE ".codex")

        { Install-WinUtilAISkill -Source "owner/repo" } | Should -Throw "No AI coding tool found*"

        Should -Invoke Install-WinUtilProgramWinget -Times 0 -Exactly
        Should -Invoke Start-Process -Times 0 -Exactly
    }

    It "installs Node.js and Git first when they are missing or too old" {
        $script:nodeVersion = "v18.20.0"
        Mock Get-Command { } -ParameterFilter { $Name -eq "git" }
        Mock Install-WinUtilProgramWinget { $script:nodeVersion = "v24.1.0" }

        Install-WinUtilAISkill -Source "owner/repo"

        Should -Invoke Install-WinUtilProgramWinget -Times 1 -Exactly -ParameterFilter {
            ($Programs -join ",") -eq "OpenJS.NodeJS.LTS,Git.Git"
        }
        Should -Invoke Start-Process -Times 1 -Exactly
    }

    It "stops when an old Node.js stays first on PATH" {
        $script:nodeVersion = "v18.20.0"

        { Install-WinUtilAISkill -Source "owner/repo" } | Should -Throw "Node.js 22.20*"

        Should -Invoke Start-Process -Times 0 -Exactly
    }

    It "fails the job when the skills CLI fails" {
        Mock Start-Process { [pscustomobject]@{ ExitCode = 1 } }

        { Install-WinUtilAISkill -Source "owner/repo" } | Should -Throw "*exit code 1*"
    }
}

Describe "Install-WinUtilCodebaseMemory" {
    It "reports an installer exit code of <ExitCode> correctly and removes the installer" -TestCases @(
        @{ ExitCode = 0 }
        @{ ExitCode = 3 }
    ) {
        param($ExitCode)

        Mock Invoke-WebRequest {
            $script:installerPath = $OutFile
            Set-Content -LiteralPath $OutFile -Value "exit $ExitCode"
        }

        if ($ExitCode) {
            { Install-WinUtilCodebaseMemory } | Should -Throw "*exit code 3*"
        } else {
            { Install-WinUtilCodebaseMemory } | Should -Not -Throw
        }
        Test-Path -LiteralPath $script:installerPath | Should -BeFalse
    }
}

Describe "Search-WinUtilSkill" {
    BeforeEach {
        Mock Invoke-RestMethod {
            [pscustomobject]@{ skills = @(
                [pscustomobject]@{ source = "owner/repo"; skillId = "ckmdesign"; name = "ckm:design"; installs = 12 }
                [pscustomobject]@{ source = "docs.example.com"; skillId = "docs"; name = "docs"; installs = 3 }
            ) }
        }
    }

    It "searches with an escaped query and returns installable names" {
        $found = @(Search-WinUtilSkill -Query " c# & web ")

        Should -Invoke Invoke-RestMethod -Times 1 -Exactly -ParameterFilter { $Uri.AbsoluteUri -like "*/api/search?*q=c%23%20%26%20web" }
        $found.Name | Should -Be @("ckm:design", "docs")
        $found.Url | Should -Be @("https://skills.sh/owner/repo/ckmdesign", "https://skills.sh/site/docs.example.com/docs")
    }

    It "lists the most installed skills when the query is too short to search" {
        $null = Search-WinUtilSkill -Query "a"

        Should -Invoke Invoke-RestMethod -Times 1 -Exactly -ParameterFilter { "$Uri" -like "*/api/skills/all-time/0" }
    }
}

Describe "Start-WinUtilSkillInstall" {
    It "queues one job per source with all of its skills" {
        $script:queued = @()
        Mock Start-WinUtilJob { $script:queued += "$($Parameters.Source)=$($Parameters.Skill -join ',')" }

        Start-WinUtilSkillInstall -Skill @(
            [pscustomobject]@{ Source = "a/one"; Name = "x" }
            [pscustomobject]@{ Source = "b/two"; Name = "y" }
            [pscustomobject]@{ Source = "a/one"; Name = "z" }
        )

        $script:queued | Should -Be @("a/one=x,z", "b/two=y")
    }
}
