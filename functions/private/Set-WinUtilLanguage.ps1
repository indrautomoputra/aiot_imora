function Set-WinUtilLanguage {
    <#
    .SYNOPSIS
        Switches every visible text in the window between Indonesian and English.
    .DESCRIPTION
        The interface is written in Indonesian. $sync.configs.localeEn maps each Indonesian
        text to its English form, so the window is translated in place without a restart.
        Switching back uses the same map reversed. Content built later (lazy tabs) is
        translated by calling this again with the current language.
    .PARAMETER Language
        "id" or "en".
    .PARAMETER Root
        Element to translate; defaults to the main window.
    #>
    param(
        [ValidateSet("id", "en")]
        [string]$Language = "id",
        $Root = $sync.Form
    )

    if ($null -eq $Root -or $null -eq $sync.configs.localeEn) { return }

    if ($null -eq $sync.LanguageMaps) {
        $toEnglish = @{}
        $toIndonesian = @{}
        foreach ($pair in $sync.configs.localeEn.PSObject.Properties) {
            $toEnglish[$pair.Name] = [string]$pair.Value
            $toIndonesian[[string]$pair.Value] = $pair.Name
        }
        $sync.LanguageMaps = @{ en = $toEnglish; id = $toIndonesian }
    }
    $map = $sync.LanguageMaps[$Language]
    $sync.preferences.language = $Language

    # Category labels carry a "- " / "+ " collapse marker that the search relies on
    $translate = {
        param($text)
        if ($text -isnot [string] -or $text.Length -eq 0) { return $null }
        $prefix = ""
        $body = $text
        if ($text -match '^[+-] ') { $prefix = $text.Substring(0, 2); $body = $text.Substring(2) }
        # Runs inside a sentence keep the spaces that join them to their neighbours
        $trimmed = $body.Trim()
        $value = $map[$trimmed]
        if ($null -eq $value) { return $null }
        $lead = $body.Substring(0, $body.Length - $body.TrimStart().Length)
        $trail = $body.Substring($body.TrimEnd().Length)
        return $prefix + $lead + $value + $trail
    }

    $stack = [System.Collections.Generic.Stack[object]]::new()
    $stack.Push($Root)
    while ($stack.Count -gt 0) {
        $node = $stack.Pop()

        if ($node -is [Windows.Controls.TextBlock]) {
            $inlines = @($node.Inlines)
            if ($inlines.Count -le 1) {
                $new = & $translate $node.Text
                if ($null -ne $new) { $node.Text = $new }
            } else {
                # Labels split by an underlined access key are translated as one sentence
                $whole = (($inlines | ForEach-Object { (New-Object Windows.Documents.TextRange($_.ContentStart, $_.ContentEnd)).Text }) -join "")
                $new = & $translate $whole
                if ($null -ne $new) { $node.Text = $new }
            }
        } elseif ($node -is [Windows.Documents.Run]) {
            $new = & $translate $node.Text
            if ($null -ne $new) { $node.Text = $new }
        } elseif ($node -is [Windows.Controls.HeaderedItemsControl]) {
            $new = & $translate $node.Header
            if ($null -ne $new) { $node.Header = $new }
        } elseif ($node -is [Windows.Controls.ContentControl]) {
            $new = & $translate $node.Content
            if ($null -ne $new) { $node.Content = $new }
        }

        if ($node -is [Windows.DependencyObject]) {
            if ($node -is [Windows.FrameworkElement] -or $node -is [Windows.FrameworkContentElement]) {
                $new = & $translate $node.ToolTip
                if ($null -ne $new) { $node.ToolTip = $new }
            }
            foreach ($property in [Windows.Automation.AutomationProperties]::NameProperty, [Windows.Automation.AutomationProperties]::HelpTextProperty) {
                $new = & $translate $node.GetValue($property)
                if ($null -ne $new) { $node.SetValue($property, $new) }
            }
            foreach ($child in [Windows.LogicalTreeHelper]::GetChildren($node)) {
                if ($child -is [Windows.DependencyObject]) { $stack.Push($child) }
            }
        }
    }

    $button = $sync.Form.FindName("LanguageButton")
    if ($button) { $button.Content = $Language.ToUpperInvariant() }
}
