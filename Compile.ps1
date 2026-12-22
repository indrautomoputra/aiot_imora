param (
    [switch]$Run
)

$OFS = "`r`n"

# Variable to sync between runspaces
$sync = [Hashtable]::Synchronized(@{})
$sync.configs = @{}

$script = (Get-Content -Path scripts\start.ps1) -replace '#{replaceme}', (Get-Date -Format 'yy.MM.dd')
$isLocalCompile = -not [string]::Equals($env:GITHUB_ACTIONS, "true", [StringComparison]::OrdinalIgnoreCase)
$script = $script -replace '#{islocalcompile}', $isLocalCompile.ToString().ToLowerInvariant()

$script += Get-ChildItem -Path functions -Recurse -File | ForEach-Object {
    Get-Content -Path $_.FullName -Raw
}

# Translations live apart from config\ so upstream config changes still merge cleanly
$locale = Get-Content -Path locale\id.json -Raw | ConvertFrom-Json
$sync.configs.locale = [pscustomobject]@{ categories = $locale.categories }
$script += "`$sync.configs.locale = @'`r`n$($sync.configs.locale | ConvertTo-Json)`r`n'@ | ConvertFrom-Json"

# Indonesian -> English for the language button: hand-written UI strings plus the English
# originals of every config text that id.json replaces below
$englishMap = [ordered]@{}
foreach ($pair in (Get-Content -Path locale\en.json -Raw | ConvertFrom-Json).ui.PSObject.Properties) {
    $englishMap[$pair.Name] = $pair.Value
}
foreach ($pair in $locale.categories.PSObject.Properties) {
    $englishMap[[string]$pair.Value] = $pair.Name -replace ".*__", ""
}

Get-ChildItem config -File -Filter *.json | ForEach-Object {
    $obj = Get-Content -Path $_.FullName -Raw | ConvertFrom-Json

    if ($_.Name -eq "applications.json") {
        $fixed = [ordered]@{}
        foreach ($p in $obj.PSObject.Properties) {
            $fixed["WPFInstall$($p.Name)"] = $p.Value
        }
        $obj = [pscustomobject]$fixed
    }

    if ($_.BaseName -in "tweaks", "feature", "appnavigation") {
        foreach ($entry in $obj.PSObject.Properties) {
            foreach ($text in $locale.entries.($entry.Name).PSObject.Properties) {
                $original = $entry.Value.($text.Name)
                if ($original -is [string] -and $text.Value -is [string] -and $original -ne $text.Value) {
                    $englishMap[$text.Value] = $original
                }
                $entry.Value | Add-Member -NotePropertyName $text.Name -NotePropertyValue $text.Value -Force
            }
        }
    }

    $json = $obj | ConvertTo-Json -Depth 10

    $sync.configs[$_.BaseName] = $obj
    $script += "`$sync.configs.$($_.BaseName) = @'`r`n$json`r`n'@ | ConvertFrom-Json"
}

$script += "`$sync.configs.localeEn = @'`r`n$([pscustomobject]$englishMap | ConvertTo-Json)`r`n'@ | ConvertFrom-Json"

# Icons are one PNG per app in config\icons\<key>.png, named after the key in applications.json.
# They ship as a single key -> base64 map, which the Install tab reads from $sync.configs.icons.
$icons = [ordered]@{}
Get-ChildItem config\icons -File -Filter *.png | ForEach-Object {
    $icons[$_.BaseName] = [Convert]::ToBase64String([IO.File]::ReadAllBytes($_.FullName))
}
$iconsObject = [pscustomobject]$icons
$sync.configs["icons"] = $iconsObject
$script += "`$sync.configs.icons = @'`r`n$($iconsObject | ConvertTo-Json)`r`n'@ | ConvertFrom-Json"

$xaml = Get-Content -Path xaml\inputXML.xaml -Raw
$script += "`$inputXML = @'`r`n$xaml`r`n'@"

$autounattendXml = Get-Content -Path tools\autounattend.xml -Raw
$script += "`$WinUtilAutounattendXml = @'`r`n$autounattendXml`r`n'@"

$script += Get-Content -Path scripts\main.ps1 -Raw

# irm on PowerShell 5.1 reads the release download as Latin-1, so the script must be ASCII.
# Sources are ASCII (pester\ascii-source.Tests.ps1); only ConvertTo-Json writes characters like
# the ellipsis literally, so write those as \uXXXX JSON escapes.
$script = [regex]::Replace($script, '[^\x00-\x7F]', { param($m) '\u{0:x4}' -f [int][char]$m.Value })

Set-Content -Path aiot-imora.ps1 -Value $script

if ($Run) {
    .\aiot-imora.ps1
}
