#===========================================================================
# Tests - AI coding skills
#===========================================================================

BeforeAll {
    $repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
    . (Join-Path $repoRoot "functions\private\Install-WinUtilAISkill.ps1")
    . (Join-Path $repoRoot "functions\private\Install-WinUtilCodebaseMemory.ps1")

    function Step-WinUtilJob { param($Status, $State) }
    function Write-WinUtilLog { param($Message, $Level, $Component) }
    function Install-WinUtilWinget { }
    function Install-WinUtilProgramWinget { param($Action, $Programs) }
    function Complete-WinUtilPackageRun { param($Action, $Results) }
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
