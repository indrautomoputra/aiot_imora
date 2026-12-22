function Invoke-WPFDriverBackup {
    <#
    .SYNOPSIS
        Exports every third-party driver package to a new folder inside the chosen location.
    #>

    $root = Select-WinUtilFolder -Description "Choose where to save the driver backup. Use a USB or another drive if you are reinstalling Windows."
    if (-not $root) {
        Write-Warning "Driver backup cancelled."
        return
    }

    $target = Join-Path $root "Drivers_${env:COMPUTERNAME}_$(Get-Date -Format 'yyyyMMdd_HHmmss')"
    # -Force: a second backup in the same second reuses the folder instead of failing
    New-Item -Path $target -ItemType Directory -Force -ErrorAction Stop | Out-Null

    Step-WinUtilJob -Status "Backing up drivers" -State "Indeterminate"
    $exitCode = Invoke-WinUtilPnpUtil -Arguments @("/export-driver", "*", $target)
    if ($exitCode -ne 0) {
        throw "pnputil failed with exit code $exitCode. The backup in $target may be incomplete."
    }

    $count = @(Get-ChildItem -LiteralPath $target -Filter *.inf -Recurse -File).Count
    if ($count -eq 0) {
        throw "No drivers were exported to $target."
    }

    Show-WinUtilMessage -Message "$count driver package(s) saved to:`n$target" -Title "Driver Backup" | Out-Null
}
