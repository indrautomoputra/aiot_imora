function Format-WinUtilDiskHealth {
    <#
    .SYNOPSIS
        Describes one disk. A value the disk does not report is shown as such, never as healthy.
    #>
    param(
        [Parameter(Mandatory)]$Disk,
        $Counter
    )

    $show = { param($Value, $Unit) if ($null -eq $Value) { "Not available" } else { "$Value$Unit" } }
    # Drives that do not report a temperature or wear return 0 instead of nothing
    $temperature = if ($Counter.Temperature) { $Counter.Temperature } else { $null }
    $wear = if ($Counter.Wear -eq 0) { "0% used (new, or not reported)" } else { & $show $Counter.Wear "% used" }

    @(
        "$($Disk.FriendlyName) ($($Disk.MediaType), $([math]::Round($Disk.Size / 1GB)) GB)"
        "  Status: $(& $show $Disk.HealthStatus)"
        "  Wear: $wear"
        "  Temperature: $(& $show $temperature ' C')"
        "  Power-on hours: $(& $show $Counter.PowerOnHours)"
        "  Uncorrected read errors: $(& $show $Counter.ReadErrorsUncorrected)"
        "  Uncorrected write errors: $(& $show $Counter.WriteErrorsUncorrected)"
    ) -join "`n"
}

function Invoke-WPFDiskHealth {
    <#
    .SYNOPSIS
        Shows the health data Windows can read from each physical disk. Changes nothing.
    #>

    $disks = @(Get-PhysicalDisk -ErrorAction Stop)
    if ($disks.Count -eq 0) {
        throw "Windows did not report any physical disks."
    }

    $report = foreach ($disk in $disks) {
        # Many USB enclosures have no counters; the rest of the report still stands
        $counter = $disk | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
        Format-WinUtilDiskHealth -Disk $disk -Counter $counter
    }

    $icon = if (@($disks | Where-Object { "$($_.HealthStatus)" -ne "Healthy" }).Count -gt 0) { "Warning" } else { "Information" }
    Show-WinUtilMessage -Title "Disk Health" -Icon $icon -Message (($report -join "`n`n") + "`n`nA healthy status is not a guarantee. Keep a backup.") | Out-Null
}
