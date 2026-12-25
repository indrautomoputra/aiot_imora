function Show-WinUtilSkillBrowser {
    <#
    .SYNOPSIS
        Opens a window to search the skills.sh catalogue and install the ticked skills
    #>

    $window = [Windows.Markup.XamlReader]::Parse(@'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="skills.sh" Width="720" Height="640" MinWidth="480" MinHeight="360"
        WindowStartupLocation="CenterOwner" ShowInTaskbar="False">
    <DockPanel Margin="16">
        <DockPanel DockPanel.Dock="Top">
            <Button Name="Search" DockPanel.Dock="Right" Content="Cari" Width="100" Height="32" Margin="8,0,0,0" IsDefault="True"/>
            <TextBox Name="Query" Height="32" AutomationProperties.Name="Cari skill"/>
        </DockPanel>
        <TextBlock DockPanel.Dock="Top" Margin="0,10" TextWrapping="Wrap" Text="Skill dibuat pihak ketiga dan berjalan dengan izin alat AI Anda. Klik namanya untuk memeriksa isinya sebelum memasang."/>
        <DockPanel DockPanel.Dock="Bottom" Margin="0,12,0,0">
            <Button Name="Install" DockPanel.Dock="Right" Content="Pasang yang dipilih" Width="190" Height="34" Margin="8,0,0,0" IsEnabled="False" Style="{DynamicResource PrimaryButtonStyle}"/>
            <TextBlock Name="Status" VerticalAlignment="Center" TextWrapping="Wrap" AutomationProperties.LiveSetting="Polite"/>
        </DockPanel>
        <ListBox Name="Results" SelectionMode="Multiple" Background="Transparent" BorderBrush="{DynamicResource BorderColor}"
                 ScrollViewer.HorizontalScrollBarVisibility="Disabled">
            <ListBox.ItemContainerStyle>
                <Style TargetType="ListBoxItem">
                    <Setter Property="AutomationProperties.Name" Value="{Binding Name}"/>
                    <Setter Property="Template">
                        <Setter.Value>
                            <ControlTemplate TargetType="ListBoxItem">
                                <Border Name="Row" Background="Transparent" BorderBrush="Transparent" BorderThickness="1" Padding="6,4">
                                    <DockPanel>
                                        <CheckBox DockPanel.Dock="Left" VerticalAlignment="Center" Focusable="False" IsChecked="{Binding IsSelected, RelativeSource={RelativeSource TemplatedParent}, Mode=TwoWay}"/>
                                        <StackPanel Margin="8,0,0,0">
                                            <TextBlock FontWeight="SemiBold"><Hyperlink NavigateUri="{Binding Url}" Foreground="{DynamicResource LinkForegroundColor}" Focusable="False"><Run Text="{Binding Name, Mode=OneWay}"/></Hyperlink></TextBlock>
                                            <TextBlock Opacity="0.75" Foreground="{DynamicResource MainForegroundColor}"><Run Text="{Binding Source, Mode=OneWay}"/><Run Text="{Binding Installs, Mode=OneWay, StringFormat='  -  {0:N0} install'}"/></TextBlock>
                                        </StackPanel>
                                    </DockPanel>
                                </Border>
                                <ControlTemplate.Triggers>
                                    <Trigger Property="IsKeyboardFocused" Value="True">
                                        <Setter TargetName="Row" Property="BorderBrush" Value="{DynamicResource ToggleButtonOnColor}"/>
                                    </Trigger>
                                </ControlTemplate.Triggers>
                            </ControlTemplate>
                        </Setter.Value>
                    </Setter>
                </Style>
            </ListBox.ItemContainerStyle>
        </ListBox>
    </DockPanel>
</Window>
'@)
    $window.Resources.MergedDictionaries.Add($sync.Form.Resources)
    $window.Owner = $sync.Form
    $window.SetResourceReference([Windows.Controls.Control]::BackgroundProperty, "MainBackgroundColor")

    # Shared because results arrive from a worker, after the click that asked for them has returned
    $sync.SkillBrowser = @{}
    foreach ($name in "Query", "Search", "Results", "Status", "Install") {
        $sync.SkillBrowser[$name] = $window.FindName($name)
    }
    if ($sync.preferences.language -eq "en") { Set-WinUtilLanguage -Language "en" -Root $window }

    $sync.SkillBrowser.Search.Add_Click({ Update-WinUtilSkillBrowser })
    $sync.SkillBrowser.Results.Add_SelectionChanged({
        $sync.SkillBrowser.Install.IsEnabled = $sync.SkillBrowser.Results.SelectedItems.Count -gt 0
    })
    $sync.SkillBrowser.Results.AddHandler(
        [Windows.Documents.Hyperlink]::RequestNavigateEvent,
        [Windows.Navigation.RequestNavigateEventHandler]{
            param($eventSender, $navigation)
            $null = $eventSender
            Start-Process $navigation.Uri.AbsoluteUri
            $navigation.Handled = $true
        })
    $sync.SkillBrowser.Install.Add_Click({
        Start-WinUtilSkillInstall -Skill @($sync.SkillBrowser.Results.SelectedItems)
        $sync.SkillBrowser.Results.UnselectAll()
        Set-WinUtilSkillStatus "Sedang dipasang. Progres tampil di jendela utama."
    })
    $window.Add_PreviewKeyDown({ if ($_.Key -eq "Escape") { $this.Close() } })

    Update-WinUtilSkillBrowser
    $null = $sync.SkillBrowser.Query.Focus()
    $null = $window.ShowDialog()
}

function Set-WinUtilSkillStatus {
    param([string]$Text)

    $sync.SkillBrowser.Status.Text = $Text
    if ($sync.preferences.language -eq "en") { Set-WinUtilLanguage -Language "en" -Root $sync.SkillBrowser.Status }
}

function Update-WinUtilSkillBrowser {
    <#
    .SYNOPSIS
        Fills the list with what the search box asks for, without blocking the window
    #>

    $sync.SkillBrowser.Search.IsEnabled = $false
    Set-WinUtilSkillStatus "Memuat..."

    $null = Invoke-WPFRunspace -ArgumentList $sync.SkillBrowser.Query.Text -ScriptBlock {
        param($Query)

        $found = @()
        $status = ""
        try {
            $found = @(Search-WinUtilSkill -Query $Query)
            if (-not $found) { $status = "Tidak ada skill yang cocok." }
        } catch {
            Write-WinUtilLog -Level "ERROR" -Component "Skill" -Message "skills.sh search failed: $($_.Exception.Message)"
            $status = "skills.sh tidak bisa dibuka. Periksa internet, lalu tekan Cari."
        }

        Invoke-WPFUIThread -Async -Parameters @{ Found = $found; Status = $status } -ScriptBlock {
            param($Found, $Status)
            $sync.SkillBrowser.Results.ItemsSource = $Found
            $sync.SkillBrowser.Search.IsEnabled = $true
            Set-WinUtilSkillStatus $Status
        }
    }
}

function Start-WinUtilSkillInstall {
    <#
    .SYNOPSIS
        Queues one install job per repository, so one that fails does not stop the others
    #>
    param([object[]]$Skill)

    foreach ($group in $Skill | Group-Object -Property Source) {
        $parameters = @{ Source = $group.Name; Skill = [string[]]$group.Group.Name }
        Start-WinUtilJob -Name "Skill: $($group.Name)" -QueueIfBusy -Parameters $parameters -ScriptBlock {
            param($Source, $Skill)
            Install-WinUtilAISkill -Source $Source -Skill $Skill
        }
    }
}
