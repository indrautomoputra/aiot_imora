function Select-WinUtilFolder {
    <#
    .SYNOPSIS
        Asks for a folder on the interface thread. Returns nothing when cancelled.
    #>
    param([Parameter(Mandatory)][string]$Description)

    Invoke-WPFUIThread -PassThru -Parameters @{ Description = $Description } -ScriptBlock {
        param($Description)

        Add-Type -AssemblyName System.Windows.Forms
        $dialog = [System.Windows.Forms.FolderBrowserDialog]::new()
        try {
            $dialog.Description = $Description
            if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
                $dialog.SelectedPath
            }
        } finally {
            $dialog.Dispose()
        }
    }
}
