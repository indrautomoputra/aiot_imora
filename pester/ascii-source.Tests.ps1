Describe "Compiled source text" {
    It "is ASCII, because irm on PowerShell 5.1 reads the release download as Latin-1" {
        $repoRoot = Split-Path -Parent $PSScriptRoot
        $files = @(Get-ChildItem -LiteralPath (Join-Path $repoRoot "config"), (Join-Path $repoRoot "locale") -Filter *.json -File) +
            @(Get-ChildItem -LiteralPath (Join-Path $repoRoot "functions"), (Join-Path $repoRoot "scripts") -Filter *.ps1 -File -Recurse) +
            @(Get-Item -LiteralPath (Join-Path $repoRoot "xaml\inputXML.xaml"), (Join-Path $repoRoot "Compile.ps1"))

        $offenders = foreach ($file in $files) {
            # The BOM is dropped when the file is parsed at compile time
            $text = [IO.File]::ReadAllText($file.FullName, [Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
            if ($text -match '[^\x00-\x7F]') { $file.FullName.Substring($repoRoot.Length + 1) }
        }

        $offenders | Should -BeNullOrEmpty
    }
}
