function Get-WinUtilBackupPageKey {
    # feature.json holds these with the rest, but they have a page of their own
    # ForEach-Object, not .Name: on no match .Name yields $null, which -ExcludeProperty rejects
    $sync.configs.feature.PSObject.Properties | Where-Object { $_.Value.category -in "Backup and Restore", "PC Health" } | ForEach-Object Name
}

function Initialize-WinUtilTabContent {
    param(
        [Parameter(Mandatory = $true)]
        [string]$TabName,

        # Build in batches, letting the interface answer in between. Used by the warmup, which
        # nobody is waiting on. A tab the user just clicked is built in one go.
        [switch]$Yield
    )

    if ($null -eq $sync.InitializedTabs) {
        $sync.InitializedTabs = @{}
    }

    if ($sync.InitializedTabs[$TabName]) {
        return
    }

    # Claimed before building, not after: a yielding build lets a click through, and that click
    # would otherwise start building the same tab a second time.
    $sync.InitializedTabs[$TabName] = $true

    try {
        switch ($TabName) {
            "Install" {
                Measure-WinUtilStep -Scope "UI" -Name "Install tab: category area" -ScriptBlock {
                    Initialize-WPFUI -targetGridName "appscategory"
                }
                Measure-WinUtilStep -Scope "UI" -Name "Install tab: app area" -ScriptBlock {
                    Initialize-WPFUI -targetGridName "appspanel"
                }
                Initialize-WinUtilInstallTabControls
            }
            "Tweaks" {
                Invoke-WPFUIElements -configVariable $sync.configs.tweaks -targetGridName "tweakspanel" -columncount 2 -Yield:$Yield
            }
            "Config" {
                $entries = $sync.configs.feature | Select-Object -Property * -ExcludeProperty @(Get-WinUtilBackupPageKey)
                Invoke-WPFUIElements -configVariable $entries -targetGridName "featurespanel" -columncount 2 -Yield:$Yield
            }
            "Backup" {
                $entries = $sync.configs.feature | Select-Object -Property @(Get-WinUtilBackupPageKey)
                Invoke-WPFUIElements -configVariable $entries -targetGridName "backuppanel" -columncount 2 -Yield:$Yield
            }
            "AppX" {
                Invoke-WPFUIElements -configVariable $sync.configs.appx -targetGridName "appxpanel" -columncount 2 -Yield:$Yield
            }
            "Win11ISO" {
                if (Test-WinUtilUIAlive) {
                    $sync.Form.Dispatcher.BeginInvoke([System.Windows.Threading.DispatcherPriority]::Background, [action]{ Invoke-WinUtilBootUSBRefresh }) | Out-Null
                    $sync.Form.Dispatcher.BeginInvoke([System.Windows.Threading.DispatcherPriority]::Background, [action]{ Invoke-WinUtilISOCheckExistingWork }) | Out-Null
                }
            }
        }
        # Controls built just now start unchecked, so anything already chosen by an import or a
        # preset has to be applied to them once they exist
        Reset-WPFCheckBoxes -doToggles $true
        # Entries built after the language was switched start out in Indonesian
        if ($sync.preferences.language -eq "en") {
            Set-WinUtilLanguage -Language "en"
        }
    } catch {
        # A half built tab must be allowed to rebuild rather than staying empty forever
        $sync.InitializedTabs[$TabName] = $false
        throw
    }
}
