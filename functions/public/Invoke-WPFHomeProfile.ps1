function Invoke-WPFHomeProfile {
    <#

    .SYNOPSIS
        Runs a Home page profile: applies the Standard tweaks, then installs the profile's apps

    .PARAMETER ProfileName
        The preset in config/preset.json that lists the profile's apps

    .PARAMETER Title
        The profile's name as the Home page shows it

    #>

    param (
        [Parameter(Mandatory)][string]$ProfileName,
        [Parameter(Mandatory)][string]$Title
    )

    $appNames = @($sync.configs.preset.$ProfileName | ForEach-Object { $sync.configs.applicationsHashtable.$_.content })
    $message = "Profil '$Title' akan:`n`n1. Membuat titik pemulihan dan menerapkan tweak standar`n2. Memasang $($appNames.Count) aplikasi: $($appNames -join ', ')`n`nSemua berjalan otomatis. Lanjutkan?"
    if ((Show-WinUtilMessage -Message $message -Title "AIOT IMORA" -Button "YesNo" -Icon "Question") -ne "Yes") {
        return
    }

    Write-WinUtilLog -Component "Home" -Message "Running profile $ProfileName"
    # Tweaks first, so the restore point in the Standard preset is taken before anything changes
    Invoke-WPFPresets "Standard" -checkboxfilterpattern "WPFTweak*"
    Invoke-WPFtweaksbutton
    Invoke-WPFPresets $ProfileName -checkboxfilterpattern "WPFInstall*"
    Invoke-WPFInstall
}
