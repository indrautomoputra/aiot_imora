#===========================================================================
# Tests - Home page profiles

BeforeAll {
    $script:repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
    . (Join-Path $script:repoRoot "functions\public\Invoke-WPFHomeProfile.ps1")

    function Show-WinUtilMessage { param($Message, $Title, $Button, $Icon) }
    function Write-WinUtilLog { param($Message, $Level, $Component) }
    function Invoke-WPFPresets { param($preset, $imported, $checkboxfilterpattern) }
    function Invoke-WPFtweaksbutton { }
    function Invoke-WPFInstall { }
}

Describe "Invoke-WPFHomeProfile" {
    BeforeEach {
        $global:sync = @{
            configs = @{
                preset = [pscustomobject]@{ KantorIM = @("WPFInstallqgis-ltr") }
                applicationsHashtable = @{ "WPFInstallqgis-ltr" = [pscustomobject]@{ content = "QGIS (LTR)" } }
            }
        }
        Mock Invoke-WPFPresets {}
        Mock Invoke-WPFtweaksbutton {}
        Mock Invoke-WPFInstall {}
    }

    It "does nothing when the user declines" {
        Mock Show-WinUtilMessage { "No" }
        Invoke-WPFHomeProfile -ProfileName "KantorIM" -Title "Kantor IM"
        Should -Invoke Invoke-WPFtweaksbutton -Times 0 -Exactly
        Should -Invoke Invoke-WPFInstall -Times 0 -Exactly
    }

    It "names the profile's apps and applies Standard tweaks before installing them" {
        Mock Show-WinUtilMessage { "Yes" } -ParameterFilter { $Message -like "*QGIS (LTR)*" }
        Invoke-WPFHomeProfile -ProfileName "KantorIM" -Title "Kantor IM"
        Should -Invoke Invoke-WPFPresets -Times 1 -Exactly -ParameterFilter { $preset -eq "Standard" -and $checkboxfilterpattern -eq "WPFTweak*" }
        Should -Invoke Invoke-WPFPresets -Times 1 -Exactly -ParameterFilter { $preset -eq "KantorIM" -and $checkboxfilterpattern -eq "WPFInstall*" }
        Should -Invoke Invoke-WPFtweaksbutton -Times 1 -Exactly
        Should -Invoke Invoke-WPFInstall -Times 1 -Exactly
    }

    It "lists only apps that exist in applications.json" {
        $presets = Get-Content (Join-Path $script:repoRoot "config\preset.json") -Raw | ConvertFrom-Json
        $apps = Get-Content (Join-Path $script:repoRoot "config\applications.json") -Raw | ConvertFrom-Json
        foreach ($key in @($presets.KantorIM) + @($presets.Pribadi)) {
            $apps.PSObject.Properties.Name | Should -Contain ($key -replace '^WPFInstall', '')
        }
    }
}
