function Invoke-WPFDriverRestore {
    <#
    .SYNOPSIS
        Installs the driver packages found in a backup folder. Works offline.
    #>

    $source = Select-WinUtilFolder -Description "Choose the driver backup folder."
    if (-not $source) {
        Write-Warning "Driver restore cancelled."
        return
    }

    $count = @(Get-ChildItem -LiteralPath $source -Filter *.inf -Recurse -File -ErrorAction Stop).Count
    if ($count -eq 0) {
        throw "No driver packages (.inf) were found in $source."
    }

    $answer = Show-WinUtilMessage -Title "Driver Restore" -Button "YesNo" -Icon "Warning" -Message "Install $count driver package(s) from:`n$source`n`nOnly restore drivers that came from this same PC. The screen or network may drop briefly."
    if ("$answer" -ne "Yes") {
        Write-Warning "Driver restore cancelled."
        return
    }

    Step-WinUtilJob -Status "Restoring drivers" -State "Indeterminate"
    $exitCode = Invoke-WinUtilPnpUtil -Arguments @("/add-driver", (Join-Path $source "*.inf"), "/subdirs", "/install")

    $message = switch ($exitCode) {
        0       { "Drivers were restored." }
        259     { "Nothing needed updating: the devices already use these drivers or newer ones." }
        1641    { "Drivers were restored. Windows is restarting to finish." }
        3010    { "Drivers were restored. Restart Windows to finish." }
        default { throw "pnputil failed with exit code $exitCode. Some drivers may not have been installed; see the log." }
    }
    Show-WinUtilMessage -Message $message -Title "Driver Restore" | Out-Null
}
