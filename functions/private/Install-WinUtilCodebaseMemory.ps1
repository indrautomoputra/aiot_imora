function Install-WinUtilCodebaseMemory {
    <#
    .SYNOPSIS
        Installs or updates codebase-memory-mcp with its official installer

    .DESCRIPTION
        The installer verifies the download's checksum, then adds the MCP server to every AI
        coding tool it detects.
    #>

    Step-WinUtilJob -Status "Installing Codebase Memory MCP" -State "Indeterminate"
    Write-WinUtilLog -Component "Skill" -Message "Installing codebase-memory-mcp"

    $installer = Join-Path $env:TEMP "codebase-memory-mcp-$([guid]::NewGuid()).ps1"
    try {
        Invoke-WebRequest -Uri "https://raw.githubusercontent.com/DeusData/codebase-memory-mcp/main/install.ps1" -OutFile $installer -UseBasicParsing -TimeoutSec 60

        # A process of its own, because the installer ends with exit
        $process = Start-Process -FilePath powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$installer`"" -NoNewWindow -PassThru
        # Not -Wait: that also waits for the background daemon the installer can leave running.
        # Reading Handle keeps ExitCode available after the process ends.
        $null = $process.Handle
        $process.WaitForExit()
        if ($process.ExitCode -ne 0) {
            throw "The codebase-memory-mcp installer failed with exit code $($process.ExitCode). See the console for the reason."
        }
    } finally {
        Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue
    }

    Write-WinUtilLog -Component "Skill" -Message "Installed codebase-memory-mcp"
}
