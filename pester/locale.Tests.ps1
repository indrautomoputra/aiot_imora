#===========================================================================
# Tests - Indonesian translation
#===========================================================================

Describe "locale/id.json" {
    It "covers every tweak, feature and app action, and names no missing entry" {
        $root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
        $locale = Get-Content (Join-Path $root "locale\id.json") -Raw | ConvertFrom-Json
        $keys = foreach ($name in "tweaks", "feature", "appnavigation") {
            (Get-Content (Join-Path $root "config\$name.json") -Raw | ConvertFrom-Json).PSObject.Properties.Name
        }

        Compare-Object @($keys) @($locale.entries.PSObject.Properties.Name) | Should -BeNullOrEmpty
    }
}
