function Get-WinUtilCategoryLabel {
    <#
    .SYNOPSIS
        Returns the category name to show. The key itself stays English because filters use it.
    #>
    param([string]$Category)

    $translated = $sync.configs.locale.categories.$Category
    if ($translated) { return $translated }
    return $Category -replace ".*__", ""
}
