#===========================================================================
# Tests - Driver backup, PC profile and disk health
#===========================================================================

BeforeAll {
    $script:repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
    foreach ($name in "Invoke-WPFDriverBackup", "Invoke-WPFDriverRestore", "Invoke-WPFCaptureProfile", "Invoke-WPFDiskHealth") {
        . (Join-Path $script:repoRoot "functions\public\$name.ps1")
    }
    function Select-WinUtilFolder { param($Description) }
    function Invoke-WinUtilPnpUtil { param($Arguments) }
    function Invoke-WinUtilCurrentSystem { param($CheckBox, [switch]$BypassToggleStatusCache) }
    function Invoke-WPFUIThread { param($ScriptBlock, $Parameters, [switch]$PassThru) }
    function Show-WinUtilMessage { param($Message, $Title, $Button, $Icon) }
    function Step-WinUtilJob { param($Status, $Percent, $State) }
}

Describe "Driver backup" {
    BeforeEach {
        Mock Select-WinUtilFolder { "$TestDrive" }
        Mock Show-WinUtilMessage { }
    }

    It "does nothing when cancelled" {
        Mock Select-WinUtilFolder { }
        Mock Invoke-WinUtilPnpUtil { 0 }
        Invoke-WPFDriverBackup -WarningAction SilentlyContinue
        Should -Invoke Invoke-WinUtilPnpUtil -Times 0 -Exactly
    }

    It "exports every driver into a new folder" {
        Mock Invoke-WinUtilPnpUtil { Set-Content (Join-Path $Arguments[2] "a.inf") "x"; 0 }
        Invoke-WPFDriverBackup
        Should -Invoke Invoke-WinUtilPnpUtil -Times 1 -Exactly -ParameterFilter {
            $Arguments[0] -eq "/export-driver" -and $Arguments[1] -eq "*" -and $Arguments[2] -like "$TestDrive\Drivers_*"
        }
        Should -Invoke Show-WinUtilMessage -Times 1 -Exactly
    }

    It "fails when pnputil fails or exports nothing" {
        Mock Invoke-WinUtilPnpUtil { 5 }
        { Invoke-WPFDriverBackup } | Should -Throw "*exit code 5*"
        Start-Sleep -Seconds 1
        Mock Invoke-WinUtilPnpUtil { 0 }
        { Invoke-WPFDriverBackup } | Should -Throw "*No drivers*"
    }
}

Describe "Driver restore" {
    BeforeEach {
        $script:folder = Join-Path $TestDrive ([guid]::NewGuid())
        New-Item $script:folder -ItemType Directory | Out-Null
        Mock Select-WinUtilFolder { $script:folder }
        Mock Show-WinUtilMessage { "Yes" }
        Mock Invoke-WinUtilPnpUtil { 3010 }
    }

    It "refuses a folder without drivers" {
        { Invoke-WPFDriverRestore } | Should -Throw "*No driver packages*"
        Should -Invoke Invoke-WinUtilPnpUtil -Times 0 -Exactly
    }

    It "does not install without a yes" {
        Set-Content (Join-Path $script:folder "a.inf") "x"
        Mock Show-WinUtilMessage { "No" }
        Invoke-WPFDriverRestore -WarningAction SilentlyContinue
        Should -Invoke Invoke-WinUtilPnpUtil -Times 0 -Exactly
    }

    It "reports a needed restart, and throws on an unknown code" {
        Set-Content (Join-Path $script:folder "a.inf") "x"
        Invoke-WPFDriverRestore
        Should -Invoke Show-WinUtilMessage -Times 1 -Exactly -ParameterFilter { $Message -like "*Restart Windows*" }
        Mock Invoke-WinUtilPnpUtil { 2 }
        { Invoke-WPFDriverRestore } | Should -Throw "*exit code 2*"
    }
}

Describe "PC profile" {
    It "writes a flat list that Import accepts" {
        $script:file = Join-Path $TestDrive "profile.json"
        Mock Invoke-WPFUIThread { $script:file }
        Mock Show-WinUtilMessage { }
        Mock Invoke-WinUtilCurrentSystem { "WPFInstallgit" } -ParameterFilter { $CheckBox -eq "winget" }
        Mock Invoke-WinUtilCurrentSystem { "WPFToggleDarkMode"; "WPFOther" } -ParameterFilter { $CheckBox -eq "tweaks" }

        Invoke-WPFCaptureProfile

        $saved = Get-Content -LiteralPath $script:file -Raw | ConvertFrom-Json
        $saved | Should -Be @("WPFInstallgit", "WPFToggleDarkMode")
    }
}

Describe "Disk health" {
    BeforeAll {
        $script:disk = [pscustomobject]@{ FriendlyName = "Disk"; MediaType = "SSD"; Size = 500GB; HealthStatus = "Healthy" }
    }

    It "shows missing data as not available" {
        $text = Format-WinUtilDiskHealth -Disk $script:disk -Counter $null
        $text | Should -Match "Wear: Not available"
        $text | Should -Match "Temperature: Not available"
        $text | Should -Match "write errors: Not available"
    }

    It "shows reported values" {
        $counter = [pscustomobject]@{ Wear = 7; Temperature = 41; PowerOnHours = 1200; ReadErrorsUncorrected = 0; WriteErrorsUncorrected = 0 }
        $text = Format-WinUtilDiskHealth -Disk $script:disk -Counter $counter
        $text | Should -Match "Wear: 7% used"
        $text | Should -Match "Temperature: 41 C"
        $text | Should -Match "read errors: 0"
    }
}
