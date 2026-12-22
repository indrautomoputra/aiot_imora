function Invoke-WinUtilPnpUtil {
    <#
    .SYNOPSIS
        Runs pnputil, sends its output to the session log and returns the exit code.
    #>
    param([Parameter(Mandatory)][string[]]$Arguments)

    & pnputil.exe @Arguments | ForEach-Object {
        if (-not [string]::IsNullOrWhiteSpace($_)) {
            Write-WinUtilLog -Component "Drivers" -Message $_
        }
    }
    return $LASTEXITCODE
}
