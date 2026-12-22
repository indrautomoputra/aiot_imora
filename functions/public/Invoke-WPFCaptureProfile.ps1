function Invoke-WPFCaptureProfile {
    <#
    .SYNOPSIS
        Saves what is installed and applied on this PC as a file the normal Import can read.

    .DESCRIPTION
        Uses the same flat list of keys as Invoke-WPFImpex, so restoring needs no second importer.
        Only apps in the catalog and tweaks whose state can be read are captured.
    #>

    $path = Invoke-WPFUIThread -PassThru -ScriptBlock {
        Add-Type -AssemblyName System.Windows.Forms
        $dialog = [System.Windows.Forms.SaveFileDialog]::new()
        try {
            $dialog.Title = "Save PC Profile"
            $dialog.Filter = "JSON Files (*.json)|*.json"
            $dialog.FileName = "Profile_${env:COMPUTERNAME}_$(Get-Date -Format 'yyyyMMdd').json"
            if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                $dialog.FileName
            }
        } finally {
            $dialog.Dispose()
        }
    }
    if (-not $path) {
        Write-Warning "PC profile cancelled."
        return
    }

    Step-WinUtilJob -Status "Reading installed apps" -Percent 10
    $apps = @(Invoke-WinUtilCurrentSystem -CheckBox "winget")

    Step-WinUtilJob -Status "Reading Windows settings" -Percent 60
    # Import rejects the whole file on one unknown key, so only pass on the prefixes it accepts
    $settings = @(Invoke-WinUtilCurrentSystem -CheckBox "tweaks" -BypassToggleStatusCache |
        Where-Object { $_ -match '^WPF(Tweaks|Toggle)' })

    $keys = @($apps + $settings | Sort-Object -Unique)
    if ($keys.Count -eq 0) {
        throw "No supported apps or settings were found on this PC."
    }

    ConvertTo-Json -InputObject $keys | Set-Content -LiteralPath $path -Encoding UTF8 -ErrorAction Stop

    Show-WinUtilMessage -Title "PC Profile" -Message "Saved $($apps.Count) app(s) and $($settings.Count) setting(s) to:`n$path`n`nTo restore, use Import in the settings menu. Preference switches apply immediately on import; apps and tweaks are only selected." | Out-Null
}
