BeforeAll {
    $script:repoRoot = Split-Path -Parent $PSScriptRoot
    . (Join-Path $script:repoRoot "functions\private\Invoke-WinUtilBootUSB.ps1")
}

Describe "Get-WinUtilBootIsoKind" {
    It "writes hybrid images that carry a boot sector byte for byte" {
        $path = Join-Path $TestDrive "linux.iso"
        $bytes = New-Object byte[] 2048
        $bytes[510] = 0x55
        $bytes[511] = 0xAA
        [IO.File]::WriteAllBytes($path, $bytes)

        Get-WinUtilBootIsoKind -Path $path | Should -Be "Raw"
    }

    It "copies images without a boot sector, such as Windows ISOs" {
        $path = Join-Path $TestDrive "windows.iso"
        [IO.File]::WriteAllBytes($path, (New-Object byte[] 2048))

        Get-WinUtilBootIsoKind -Path $path | Should -Be "Windows"
    }

    It "treats a file shorter than one sector as not raw-bootable" {
        $path = Join-Path $TestDrive "tiny.iso"
        [IO.File]::WriteAllBytes($path, (New-Object byte[] 100))

        Get-WinUtilBootIsoKind -Path $path | Should -Be "Windows"
    }
}

Describe "Get-WinUtilBootUSBDisks" {
    It "offers only USB disks that Windows does not run from" {
        Mock Get-Disk {
            @(
                [pscustomobject]@{ Number = 0; BusType = "NVMe"; IsBoot = $true;  IsSystem = $true }
                [pscustomobject]@{ Number = 2; BusType = "USB";  IsBoot = $false; IsSystem = $false }
                [pscustomobject]@{ Number = 3; BusType = "USB";  IsBoot = $true;  IsSystem = $false }
            )
        }

        @(Get-WinUtilBootUSBDisks).Number | Should -Be @(2)
    }
}
