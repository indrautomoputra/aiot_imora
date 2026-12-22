function Get-WinUtilBootIsoKind {
    <#
    .SYNOPSIS
        Tells how an ISO must be put on a USB drive.
    .DESCRIPTION
        Linux and most other systems ship "hybrid" ISOs that carry a disk boot sector, so the
        file is written to the drive byte for byte. Windows ISOs have no such sector and only
        boot once their files are copied onto a FAT32 partition.
    .OUTPUTS
        "Raw" or "Windows".
    #>
    param([Parameter(Mandatory)][string]$Path)

    $stream = [IO.File]::OpenRead($Path)
    try {
        $sector = New-Object byte[] 512
        $read = $stream.Read($sector, 0, 512)
    } finally {
        $stream.Dispose()
    }
    if ($read -eq 512 -and $sector[510] -eq 0x55 -and $sector[511] -eq 0xAA) { return "Raw" }
    return "Windows"
}

function Get-WinUtilBootUSBDisks {
    # Only USB disks, and never the disk Windows itself runs from
    @(Get-Disk | Where-Object { $_.BusType -eq "USB" -and -not $_.IsBoot -and -not $_.IsSystem } | Sort-Object Number)
}

function Invoke-WinUtilBootUSBMode {
    param([ValidateSet("USB", "Custom")][string]$Mode)

    $isUsb = $Mode -eq "USB"
    $sync["WPFIsoModeUSB"].IsChecked = $isUsb
    $sync["WPFIsoModeCustom"].IsChecked = -not $isUsb
    $sync["WPFBootUSBPanel"].Visibility = if ($isUsb) { "Visible" } else { "Collapsed" }
    $sync["Win11ISOPanel"].Visibility = if ($isUsb) { "Collapsed" } else { "Visible" }
    if ($isUsb -and $sync["WPFBootUSBDrive"].Items.Count -eq 0) {
        Invoke-WinUtilBootUSBRefresh
    }
}

function Invoke-WinUtilBootUSBBrowse {
    Add-Type -AssemblyName System.Windows.Forms

    $dlg = [System.Windows.Forms.OpenFileDialog]::new()
    $dlg.Title  = "Pilih file ISO"
    $dlg.Filter = "Image (*.iso;*.img)|*.iso;*.img|All files (*.*)|*.*"
    $dlg.InitialDirectory = [System.Environment]::GetFolderPath("UserProfile") + "\Downloads"
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }

    $path = $dlg.FileName
    $kind = Get-WinUtilBootIsoKind -Path $path
    $sizeGB = [math]::Round((Get-Item -LiteralPath $path).Length / 1GB, 2)
    $how = if ($kind -eq "Raw") { "ditulis langsung ke USB (mode DD)" } else { "ISO Windows: disalin ke USB berformat FAT32" }

    $sync["WPFBootUSBIsoPath"].Text = $path
    $sync["WPFBootUSBIsoInfo"].Text = "$sizeGB GB, $how."
}

function Invoke-WinUtilBootUSBRefresh {
    $combo = $sync["WPFBootUSBDrive"]
    $combo.Items.Clear()
    $disks = Get-WinUtilBootUSBDisks
    $sync["BootUSBDisks"] = $disks
    if ($disks.Count -eq 0) {
        $combo.Items.Add("Tidak ada USB terdeteksi. Colokkan USB lalu tekan Muat ulang.") | Out-Null
    }
    foreach ($disk in $disks) {
        $combo.Items.Add("Disk $($disk.Number): $($disk.FriendlyName)  [$([math]::Round($disk.Size / 1GB, 1)) GB]") | Out-Null
    }
    $combo.SelectedIndex = 0
}

function Invoke-WinUtilBootUSBWrite {
    $isoPath = $sync["WPFBootUSBIsoPath"].Text
    if (-not $isoPath -or -not (Test-Path -LiteralPath $isoPath)) {
        Show-WinUtilMessage -Message "Pilih file ISO terlebih dahulu." -Title "ISO belum dipilih" -Button "OK" -Icon "Warning" | Out-Null
        return
    }

    $disks = @($sync["BootUSBDisks"])
    $index = $sync["WPFBootUSBDrive"].SelectedIndex
    if ($index -lt 0 -or $index -ge $disks.Count -or $null -eq $disks[$index]) {
        Show-WinUtilMessage -Message "Pilih USB tujuan terlebih dahulu." -Title "USB belum dipilih" -Button "OK" -Icon "Warning" | Out-Null
        return
    }
    $disk = $disks[$index]
    $isoBytes = (Get-Item -LiteralPath $isoPath).Length
    if ($isoBytes -gt $disk.Size) {
        Show-WinUtilMessage -Message "ISO ($([math]::Round($isoBytes / 1GB, 1)) GB) lebih besar dari USB ($([math]::Round($disk.Size / 1GB, 1)) GB)." -Title "USB terlalu kecil" -Button "OK" -Icon "Warning" | Out-Null
        return
    }

    $confirm = Show-WinUtilMessage -Message "SEMUA data di Disk $($disk.Number) ($($disk.FriendlyName), $([math]::Round($disk.Size / 1GB, 1)) GB) akan dihapus permanen.`n`nLanjutkan?" -Title "Hapus dan tulis USB" -Button "YesNo" -Icon "Warning"
    if ($confirm -ne "Yes") { return }

    Start-WinUtilJob -Name "Bootable USB" -Description "Menulis USB" -Parameters @{
        IsoPath    = $isoPath
        DiskNumber = [int]$disk.Number
        Kind       = Get-WinUtilBootIsoKind -Path $isoPath
    } -ScriptBlock {
        param($IsoPath, $DiskNumber, $Kind)

        Invoke-WPFUIThread -ScriptBlock { $sync["WPFBootUSBWrite"].IsEnabled = $false }
        try {
            # The drive list may be stale; check again that the target is still a removable USB disk
            $target = Get-WinUtilBootUSBDisks | Where-Object Number -EQ $DiskNumber
            if (-not $target) { throw "Disk $DiskNumber is no longer a USB drive that can be written." }

            Write-WinUtilLog -Component "BootUSB" -Message "Writing '$IsoPath' to Disk $DiskNumber ($Kind)."
            Step-WinUtilJob -Status "Menghapus isi USB" -Percent 2
            Set-Disk -Number $DiskNumber -IsReadOnly $false -ErrorAction SilentlyContinue
            # A blank disk has nothing to clear and reports that as an error
            try { Clear-Disk -Number $DiskNumber -RemoveData -RemoveOEM -Confirm:$false -ErrorAction Stop } catch {
                Write-WinUtilLog -Level "WARN" -Component "BootUSB" -Message "Clear-Disk: $($_.Exception.Message)"
            }

            if ($Kind -eq "Raw") {
                Write-WinUtilBootUSBRaw -IsoPath $IsoPath -DiskNumber $DiskNumber
            } else {
                Write-WinUtilBootUSBWindows -IsoPath $IsoPath -DiskNumber $DiskNumber
            }

            Update-Disk -Number $DiskNumber -ErrorAction SilentlyContinue
            Step-WinUtilJob -Status "USB siap dipakai" -Percent 100
            Write-WinUtilLog -Component "BootUSB" -Message "Disk $DiskNumber is ready."
            Invoke-WPFUIThread -ScriptBlock { $sync["WPFBootUSBStatus"].Text = "Selesai. USB siap dipakai untuk booting." }
            Show-WinUtilMessage -Message "USB siap dipakai untuk booting." -Title "Selesai" -Button "OK" -Icon "Info" | Out-Null
        } catch {
            Write-WinUtilLog -Level "ERROR" -Component "BootUSB" -Message "Bootable USB failed: $($_.Exception.Message)"
            $_.Exception.Data["WinUtilErrorReported"] = $true
            Show-WinUtilMessage -Message "Gagal menulis USB:`n`n$($_.Exception.Message)" -Title "Gagal" -Button "OK" -Icon "Error" | Out-Null
            throw
        } finally {
            Invoke-WPFUIThread -ScriptBlock { $sync["WPFBootUSBWrite"].IsEnabled = $true }
        }
    }
}

function Write-WinUtilBootUSBRaw {
    <#
    .SYNOPSIS
        Copies an image onto a whole physical disk, sector for sector.
    #>
    param(
        [Parameter(Mandatory)][string]$IsoPath,
        [Parameter(Mandatory)][int]$DiskNumber
    )

    if (-not ('WinUtilRawDisk' -as [type])) {
        Add-Type -TypeDefinition @"
using System;
using System.IO;
using System.Runtime.InteropServices;
using Microsoft.Win32.SafeHandles;
public static class WinUtilRawDisk {
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    static extern SafeFileHandle CreateFile(string name, uint access, uint share, IntPtr security, uint disposition, uint flags, IntPtr template);
    public static FileStream Open(int disk) {
        // GENERIC_READ | GENERIC_WRITE, shared read/write, OPEN_EXISTING, FILE_FLAG_WRITE_THROUGH
        SafeFileHandle handle = CreateFile(@"\\.\PhysicalDrive" + disk, 0xC0000000, 3, IntPtr.Zero, 3, 0x80000000, IntPtr.Zero);
        if (handle.IsInvalid) { throw new IOException("Cannot open PhysicalDrive" + disk, Marshal.GetHRForLastWin32Error()); }
        return new FileStream(handle, FileAccess.ReadWrite, 1, false);
    }
}
"@
    }

    $sectorSize = [int](Get-Disk -Number $DiskNumber).LogicalSectorSize
    if ($sectorSize -le 0) { $sectorSize = 512 }
    $chunk = 4MB
    $buffer = New-Object byte[] $chunk

    $source = [IO.File]::OpenRead($IsoPath)
    $target = [WinUtilRawDisk]::Open($DiskNumber)
    try {
        $total = $source.Length
        $written = [int64]0
        $lastPercent = -1
        while (($read = $source.Read($buffer, 0, $chunk)) -gt 0) {
            # Disks only accept whole sectors; the final piece is padded with zeros
            $length = $read
            if ($length % $sectorSize -ne 0) {
                $length = $read + ($sectorSize - ($read % $sectorSize))
                [Array]::Clear($buffer, $read, $length - $read)
            }
            $target.Write($buffer, 0, $length)
            $written += $read
            $percent = [int](5 + 93 * $written / $total)
            if ($percent -ne $lastPercent) {
                $lastPercent = $percent
                Step-WinUtilJob -Status "Menulis USB ($([math]::Round($written / 1MB)) / $([math]::Round($total / 1MB)) MB)" -Percent $percent
            }
        }
        $target.Flush()
    } finally {
        $target.Dispose()
        $source.Dispose()
    }
}

function Write-WinUtilBootUSBWindows {
    <#
    .SYNOPSIS
        Puts a Windows ISO on a fresh FAT32 partition so the drive boots on UEFI PCs.
    #>
    param(
        [Parameter(Mandatory)][string]$IsoPath,
        [Parameter(Mandatory)][int]$DiskNumber
    )

    Step-WinUtilJob -Status "Membuka ISO" -Percent 5
    $image = Mount-DiskImage -ImagePath $IsoPath -PassThru
    try {
        $isoLetter = ($image | Get-Volume).DriveLetter
        if (-not $isoLetter) { throw "The ISO was mounted but has no drive letter." }
        $isoRoot = "${isoLetter}:\"

        $installEsd = Join-Path $isoRoot "sources\install.esd"
        if ((Test-Path -LiteralPath $installEsd) -and (Get-Item -LiteralPath $installEsd).Length -ge 4GB) {
            throw "install.esd is larger than 4 GB and cannot be stored on FAT32."
        }

        Step-WinUtilJob -Status "Memformat USB (FAT32)" -Percent 10
        $disk = Get-Disk -Number $DiskNumber
        if ($disk.PartitionStyle -eq "RAW") {
            Initialize-Disk -Number $DiskNumber -PartitionStyle GPT
        }
        # FAT32 volumes made by Windows stop at 32 GB
        $partition = if ($disk.Size -gt 32GB) {
            New-Partition -DiskNumber $DiskNumber -Size 32GB -AssignDriveLetter
        } else {
            New-Partition -DiskNumber $DiskNumber -UseMaximumSize -AssignDriveLetter
        }
        $partition | Format-Volume -FileSystem FAT32 -NewFileSystemLabel "AIOTUSB" -Force -Confirm:$false | Out-Null
        $usbLetter = (Get-Partition -DiskNumber $DiskNumber -PartitionNumber $partition.PartitionNumber).DriveLetter
        if (-not $usbLetter) { throw "The USB partition has no drive letter." }
        $usbRoot = "${usbLetter}:\"

        Step-WinUtilJob -Status "Menyalin file Windows ke USB" -Percent 20
        $installWim = Join-Path $isoRoot "sources\install.wim"
        if ((Test-Path -LiteralPath $installWim) -and (Get-Item -LiteralPath $installWim).Length -gt 3800MB) {
            Invoke-WinUtilRobocopy -Source $isoRoot -Destination $usbRoot -Arguments @("/E", "/XF", "install.wim", "/NFL", "/NDL", "/NJH", "/NJS")
            Step-WinUtilJob -Status "Memecah install.wim (lebih dari 4 GB)" -Percent 60
            Split-WindowsImage -ImagePath $installWim -SplitImagePath (Join-Path $usbRoot "sources\install.swm") -FileSize 3800 -CheckIntegrity | Out-Null
        } else {
            Invoke-WinUtilRobocopy -Source $isoRoot -Destination $usbRoot -Arguments @("/E", "/NFL", "/NDL", "/NJH", "/NJS")
        }
    } finally {
        Dismount-DiskImage -ImagePath $IsoPath -ErrorAction SilentlyContinue | Out-Null
    }
}
