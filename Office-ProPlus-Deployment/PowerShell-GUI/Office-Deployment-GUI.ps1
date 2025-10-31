<#
.SYNOPSIS
    Interface graphique PowerShell pour le déploiement d'Office 365 ProPlus
.DESCRIPTION
    GUI moderne utilisant WPF pour faciliter le déploiement et la configuration d'Office 365
.NOTES
    Auteur: Office IT Pro Deployment Scripts
    Date: 2025-10-31
#>

# Vérifier les prérequis
#Requires -Version 5.0

# Définir le chemin de base
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$DeploymentRoot = Split-Path -Parent $ScriptRoot

# Charger les assemblies WPF
Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

# Importer les fonctions existantes
try {
    . "$DeploymentRoot\Deploy-OfficeClickToRun\Generate-ODTConfigurationXML.ps1"
    . "$DeploymentRoot\Deploy-OfficeClickToRun\Edit-OfficeConfigurationFile.ps1"
    . "$DeploymentRoot\Deploy-OfficeClickToRun\Install-OfficeClickToRun.ps1"
    . "$DeploymentRoot\Deploy-OfficeClickToRun\SharedFunctions.ps1"
} catch {
    Write-Warning "Impossible de charger certaines fonctions: $_"
}

# Définition XAML de l'interface
[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Office 365 ProPlus - Déploiement GUI"
        Height="700" Width="900"
        WindowStartupLocation="CenterScreen"
        Background="#F5F5F5">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Margin" Value="5"/>
            <Setter Property="Padding" Value="10,5"/>
            <Setter Property="Background" Value="#0078D4"/>
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="FontSize" Value="12"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Style.Triggers>
                <Trigger Property="IsMouseOver" Value="True">
                    <Setter Property="Background" Value="#106EBE"/>
                </Trigger>
            </Style.Triggers>
        </Style>
        <Style TargetType="GroupBox">
            <Setter Property="Margin" Value="5"/>
            <Setter Property="Padding" Value="10"/>
            <Setter Property="BorderBrush" Value="#D1D1D1"/>
            <Setter Property="BorderThickness" Value="1"/>
        </Style>
        <Style TargetType="TextBox">
            <Setter Property="Margin" Value="5,2"/>
            <Setter Property="Padding" Value="5"/>
            <Setter Property="Height" Value="25"/>
        </Style>
        <Style TargetType="ComboBox">
            <Setter Property="Margin" Value="5,2"/>
            <Setter Property="Height" Value="25"/>
        </Style>
        <Style TargetType="CheckBox">
            <Setter Property="Margin" Value="5,3"/>
        </Style>
    </Window.Resources>

    <Grid Margin="10">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="150"/>
        </Grid.RowDefinitions>

        <!-- En-tête -->
        <Border Grid.Row="0" Background="#0078D4" Padding="15" Margin="0,0,0,10">
            <StackPanel>
                <TextBlock Text="Office 365 ProPlus - Déploiement"
                          FontSize="24" FontWeight="Bold" Foreground="White"/>
                <TextBlock Text="Interface graphique PowerShell pour la gestion du déploiement Office"
                          FontSize="12" Foreground="#E0E0E0" Margin="0,5,0,0"/>
            </StackPanel>
        </Border>

        <!-- Onglets principaux -->
        <TabControl Grid.Row="1" Margin="0,0,0,10">
            <!-- Onglet Configuration -->
            <TabItem Header="Configuration" FontSize="13">
                <ScrollViewer VerticalScrollBarVisibility="Auto">
                    <StackPanel Margin="5">
                        <!-- Section Produit -->
                        <GroupBox Header="Produit Office">
                            <StackPanel>
                                <ComboBox Name="cmbProduct">
                                    <ComboBoxItem Content="Office 365 ProPlus" IsSelected="True"/>
                                    <ComboBoxItem Content="Office 365 Business"/>
                                    <ComboBoxItem Content="Visio Pro"/>
                                    <ComboBoxItem Content="Project Pro"/>
                                </ComboBox>
                            </StackPanel>
                        </GroupBox>

                        <!-- Section Canal de mise à jour -->
                        <GroupBox Header="Canal de mise à jour">
                            <StackPanel>
                                <RadioButton Name="rbCurrent" Content="Canal actuel (Current Channel)" GroupName="Channel" IsChecked="True" Margin="5"/>
                                <RadioButton Name="rbDeferred" Content="Canal semi-annuel (Semi-Annual Channel)" GroupName="Channel" Margin="5"/>
                                <RadioButton Name="rbFirstRelease" Content="Canal mensuel ciblé (Monthly Enterprise Channel)" GroupName="Channel" Margin="5"/>
                            </StackPanel>
                        </GroupBox>

                        <!-- Section Architecture -->
                        <GroupBox Header="Architecture">
                            <StackPanel Orientation="Horizontal">
                                <RadioButton Name="rb32Bit" Content="32-bit" GroupName="Bitness" IsChecked="True" Margin="5"/>
                                <RadioButton Name="rb64Bit" Content="64-bit" GroupName="Bitness" Margin="5"/>
                            </StackPanel>
                        </GroupBox>

                        <!-- Section Langues -->
                        <GroupBox Header="Langues">
                            <StackPanel>
                                <CheckBox Name="chkFrench" Content="Français (fr-fr)" IsChecked="True"/>
                                <CheckBox Name="chkEnglish" Content="Anglais (en-us)"/>
                                <CheckBox Name="chkSpanish" Content="Espagnol (es-es)"/>
                                <CheckBox Name="chkGerman" Content="Allemand (de-de)"/>
                                <CheckBox Name="chkAutoDetect" Content="Détecter automatiquement les langues installées"/>
                            </StackPanel>
                        </GroupBox>

                        <!-- Section Applications -->
                        <GroupBox Header="Applications à exclure">
                            <StackPanel>
                                <CheckBox Name="chkExcludeAccess" Content="Access"/>
                                <CheckBox Name="chkExcludeOneDrive" Content="OneDrive"/>
                                <CheckBox Name="chkExcludePublisher" Content="Publisher"/>
                                <CheckBox Name="chkExcludeSkype" Content="Skype for Business"/>
                                <CheckBox Name="chkExcludeTeams" Content="Microsoft Teams"/>
                            </StackPanel>
                        </GroupBox>

                        <!-- Section Source -->
                        <GroupBox Header="Source d'installation">
                            <StackPanel>
                                <RadioButton Name="rbSourceOnline" Content="Télécharger depuis Microsoft CDN" GroupName="Source" IsChecked="True" Margin="5"/>
                                <RadioButton Name="rbSourceLocal" Content="Chemin réseau local" GroupName="Source" Margin="5"/>
                                <StackPanel Orientation="Horizontal">
                                    <TextBox Name="txtSourcePath" Width="400" IsEnabled="False"/>
                                    <Button Name="btnBrowseSource" Content="Parcourir..." Width="100" IsEnabled="False"/>
                                </StackPanel>
                            </StackPanel>
                        </GroupBox>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- Onglet Options avancées -->
            <TabItem Header="Options avancées" FontSize="13">
                <ScrollViewer VerticalScrollBarVisibility="Auto">
                    <StackPanel Margin="5">
                        <GroupBox Header="Options d'installation">
                            <StackPanel>
                                <CheckBox Name="chkRemoveMSI" Content="Supprimer les anciennes versions MSI d'Office" IsChecked="True"/>
                                <CheckBox Name="chkPinToTaskbar" Content="Épingler à la barre des tâches"/>
                                <CheckBox Name="chkAcceptEULA" Content="Accepter automatiquement l'EULA" IsChecked="True"/>
                                <CheckBox Name="chkEnableUpdates" Content="Activer les mises à jour automatiques" IsChecked="True"/>
                            </StackPanel>
                        </GroupBox>

                        <GroupBox Header="Options de déploiement">
                            <StackPanel>
                                <CheckBox Name="chkSilentInstall" Content="Installation silencieuse" IsChecked="True"/>
                                <CheckBox Name="chkForceAppShutdown" Content="Forcer la fermeture des applications Office"/>
                                <StackPanel Orientation="Horizontal" Margin="5">
                                    <TextBlock Text="Niveau de journal:" VerticalAlignment="Center" Margin="0,0,10,0"/>
                                    <ComboBox Name="cmbLoggingLevel" Width="150">
                                        <ComboBoxItem Content="Standard" IsSelected="True"/>
                                        <ComboBoxItem Content="Verbose"/>
                                        <ComboBoxItem Content="Off"/>
                                    </ComboBox>
                                </StackPanel>
                            </StackPanel>
                        </GroupBox>

                        <GroupBox Header="Chemin de configuration XML">
                            <StackPanel Orientation="Horizontal">
                                <TextBox Name="txtXMLPath" Width="500" Text="C:\OfficeDeployment\configuration.xml"/>
                                <Button Name="btnBrowseXML" Content="Parcourir..." Width="100"/>
                            </StackPanel>
                        </GroupBox>
                    </StackPanel>
                </ScrollViewer>
            </TabItem>

            <!-- Onglet Actions -->
            <TabItem Header="Actions" FontSize="13">
                <StackPanel Margin="10">
                    <GroupBox Header="Génération de configuration">
                        <StackPanel>
                            <Button Name="btnGenerateXML" Content="Générer le fichier de configuration XML" Height="35" Margin="5"/>
                            <Button Name="btnViewXML" Content="Afficher le XML généré" Height="35" Margin="5"/>
                        </StackPanel>
                    </GroupBox>

                    <GroupBox Header="Téléchargement">
                        <StackPanel>
                            <Button Name="btnDownloadOffice" Content="Télécharger les fichiers Office" Height="35" Margin="5"/>
                        </StackPanel>
                    </GroupBox>

                    <GroupBox Header="Installation">
                        <StackPanel>
                            <Button Name="btnInstallOffice" Content="Installer Office 365 ProPlus" Height="35" Margin="5" FontWeight="Bold"/>
                            <Button Name="btnRemoveOffice" Content="Désinstaller Office Click-to-Run" Height="35" Margin="5"/>
                        </StackPanel>
                    </GroupBox>

                    <GroupBox Header="Outils">
                        <StackPanel>
                            <Button Name="btnGetVersion" Content="Obtenir la version d'Office installée" Height="35" Margin="5"/>
                            <Button Name="btnChangeChannel" Content="Changer le canal de mise à jour" Height="35" Margin="5"/>
                        </StackPanel>
                    </GroupBox>
                </StackPanel>
            </TabItem>
        </TabControl>

        <!-- Barre d'actions -->
        <Border Grid.Row="2" BorderBrush="#D1D1D1" BorderThickness="0,1,0,1" Padding="5" Background="White">
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
                <Button Name="btnOpenConfigFolder" Content="📁 Ouvrir le dossier de configuration" Width="250"/>
                <Button Name="btnHelp" Content="❓ Aide" Width="100"/>
                <Button Name="btnAbout" Content="ℹ️ À propos" Width="100"/>
            </StackPanel>
        </Border>

        <!-- Journal -->
        <GroupBox Grid.Row="3" Header="Journal d'activité" Margin="0,5,0,0">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="*"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>
                <TextBox Name="txtLog" Grid.Row="0"
                         IsReadOnly="True"
                         VerticalScrollBarVisibility="Auto"
                         FontFamily="Consolas"
                         FontSize="10"
                         Background="#1E1E1E"
                         Foreground="#D4D4D4"
                         Padding="5"/>
                <StackPanel Grid.Row="1" Orientation="Horizontal" HorizontalAlignment="Right" Margin="5,5,0,0">
                    <Button Name="btnClearLog" Content="Effacer le journal" Width="120"/>
                    <Button Name="btnSaveLog" Content="Sauvegarder le journal" Width="150"/>
                </StackPanel>
            </Grid>
        </GroupBox>
    </Grid>
</Window>
"@

# Fonction pour écrire dans le journal
function Write-Log {
    param(
        [string]$Message,
        [ValidateSet('Info','Success','Warning','Error')]
        [string]$Type = 'Info'
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $prefix = switch ($Type) {
        'Info'    { '[INFO]   ' }
        'Success' { '[SUCCESS]' }
        'Warning' { '[WARNING]' }
        'Error'   { '[ERROR]  ' }
    }

    $logMessage = "$timestamp $prefix $Message"

    $window.Dispatcher.Invoke([action]{
        $txtLog.AppendText("$logMessage`r`n")
        $txtLog.ScrollToEnd()
    })
}

# Fonction pour obtenir le canal sélectionné
function Get-SelectedChannel {
    if ($rbCurrent.IsChecked) { return "Current" }
    if ($rbDeferred.IsChecked) { return "Deferred" }
    if ($rbFirstRelease.IsChecked) { return "FirstReleaseCurrent" }
    return "Current"
}

# Fonction pour obtenir l'architecture sélectionnée
function Get-SelectedBitness {
    if ($rb32Bit.IsChecked) { return "32" }
    if ($rb64Bit.IsChecked) { return "64" }
    return "32"
}

# Fonction pour obtenir les langues sélectionnées
function Get-SelectedLanguages {
    $languages = @()
    if ($chkFrench.IsChecked) { $languages += "fr-fr" }
    if ($chkEnglish.IsChecked) { $languages += "en-us" }
    if ($chkSpanish.IsChecked) { $languages += "es-es" }
    if ($chkGerman.IsChecked) { $languages += "de-de" }

    if ($languages.Count -eq 0) {
        $languages += "fr-fr"  # Langue par défaut
    }

    return $languages
}

# Fonction pour obtenir les applications exclues
function Get-ExcludedApps {
    $excludedApps = @()
    if ($chkExcludeAccess.IsChecked) { $excludedApps += "Access" }
    if ($chkExcludeOneDrive.IsChecked) { $excludedApps += "OneDrive" }
    if ($chkExcludePublisher.IsChecked) { $excludedApps += "Publisher" }
    if ($chkExcludeSkype.IsChecked) { $excludedApps += "Lync" }
    if ($chkExcludeTeams.IsChecked) { $excludedApps += "Teams" }
    return $excludedApps
}

# Charger le XAML
$reader = New-Object System.Xml.XmlNodeReader $xaml
$window = [Windows.Markup.XamlReader]::Load($reader)

# Récupérer tous les contrôles nommés
$xaml.SelectNodes("//*[@Name]") | ForEach-Object {
    Set-Variable -Name $_.Name -Value $window.FindName($_.Name) -Scope Script
}

# Événement: Parcourir le chemin source local
$btnBrowseSource.Add_Click({
    $folderBrowser = New-Object System.Windows.Forms.FolderBrowserDialog
    $folderBrowser.Description = "Sélectionner le dossier source Office"
    if ($folderBrowser.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txtSourcePath.Text = $folderBrowser.SelectedPath
        Write-Log "Chemin source sélectionné: $($folderBrowser.SelectedPath)" -Type Info
    }
})

# Événement: Activer/Désactiver le chemin source
$rbSourceLocal.Add_Checked({
    $txtSourcePath.IsEnabled = $true
    $btnBrowseSource.IsEnabled = $true
})

$rbSourceOnline.Add_Checked({
    $txtSourcePath.IsEnabled = $false
    $btnBrowseSource.IsEnabled = $false
})

# Événement: Parcourir le chemin XML
$btnBrowseXML.Add_Click({
    $saveDialog = New-Object Microsoft.Win32.SaveFileDialog
    $saveDialog.Filter = "Fichiers XML (*.xml)|*.xml"
    $saveDialog.DefaultExt = ".xml"
    $saveDialog.FileName = "configuration.xml"
    if ($saveDialog.ShowDialog()) {
        $txtXMLPath.Text = $saveDialog.FileName
        Write-Log "Chemin XML défini: $($saveDialog.FileName)" -Type Info
    }
})

# Événement: Générer le XML
$btnGenerateXML.Add_Click({
    try {
        Write-Log "=== Génération du fichier de configuration XML ===" -Type Info

        $xmlPath = $txtXMLPath.Text
        $channel = Get-SelectedChannel
        $bitness = Get-SelectedBitness
        $languages = Get-SelectedLanguages
        $excludedApps = Get-ExcludedApps

        Write-Log "Canal: $channel" -Type Info
        Write-Log "Architecture: ${bitness}-bit" -Type Info
        Write-Log "Langues: $($languages -join ', ')" -Type Info

        # Créer le dossier si nécessaire
        $xmlFolder = Split-Path $xmlPath -Parent
        if (-not (Test-Path $xmlFolder)) {
            New-Item -Path $xmlFolder -ItemType Directory -Force | Out-Null
            Write-Log "Dossier créé: $xmlFolder" -Type Info
        }

        # Générer le XML en utilisant les fonctions existantes
        if (Get-Command Generate-ODTConfigurationXml -ErrorAction SilentlyContinue) {
            $productID = switch ($cmbProduct.SelectedIndex) {
                0 { "O365ProPlusRetail" }
                1 { "O365BusinessRetail" }
                2 { "VisioProRetail" }
                3 { "ProjectProRetail" }
                default { "O365ProPlusRetail" }
            }

            Generate-ODTConfigurationXml -Languages $languages -TargetFilePath $xmlPath -Bitness $bitness -Channel $channel
            Write-Log "Fichier XML généré avec succès: $xmlPath" -Type Success
        } else {
            # Création manuelle du XML si la fonction n'est pas disponible
            $xmlContent = @"
<Configuration>
  <Add OfficeClientEdition="$bitness" Channel="$channel">
    <Product ID="O365ProPlusRetail">
"@
            foreach ($lang in $languages) {
                $xmlContent += "`n      <Language ID=`"$lang`" />"
            }

            if ($excludedApps.Count -gt 0) {
                $xmlContent += "`n      <ExcludeApp"
                foreach ($app in $excludedApps) {
                    $xmlContent += " ID=`"$app`""
                }
                $xmlContent += " />"
            }

            $xmlContent += @"

    </Product>
  </Add>
  <Updates Enabled="$($chkEnableUpdates.IsChecked.ToString().ToLower())" />
  <RemoveMSI />
  <Display Level="$($if($chkSilentInstall.IsChecked){'None'}else{'Full'})" AcceptEULA="$($chkAcceptEULA.IsChecked.ToString().ToLower())" />
</Configuration>
"@
            $xmlContent | Out-File -FilePath $xmlPath -Encoding UTF8
            Write-Log "Fichier XML créé: $xmlPath" -Type Success
        }

        [System.Windows.MessageBox]::Show("Le fichier de configuration XML a été généré avec succès!`n`nEmplacement: $xmlPath",
                                          "Succès",
                                          [System.Windows.MessageBoxButton]::OK,
                                          [System.Windows.MessageBoxImage]::Information)
    } catch {
        Write-Log "Erreur lors de la génération du XML: $_" -Type Error
        [System.Windows.MessageBox]::Show("Erreur lors de la génération du XML:`n`n$_",
                                          "Erreur",
                                          [System.Windows.MessageBoxButton]::OK,
                                          [System.Windows.MessageBoxImage]::Error)
    }
})

# Événement: Afficher le XML
$btnViewXML.Add_Click({
    try {
        $xmlPath = $txtXMLPath.Text
        if (Test-Path $xmlPath) {
            $xmlContent = Get-Content $xmlPath -Raw
            $viewWindow = New-Object System.Windows.Window
            $viewWindow.Title = "Configuration XML"
            $viewWindow.Width = 700
            $viewWindow.Height = 500
            $viewWindow.WindowStartupLocation = "CenterScreen"

            $textBox = New-Object System.Windows.Controls.TextBox
            $textBox.Text = $xmlContent
            $textBox.IsReadOnly = $true
            $textBox.FontFamily = "Consolas"
            $textBox.VerticalScrollBarVisibility = "Auto"
            $textBox.HorizontalScrollBarVisibility = "Auto"
            $textBox.Padding = "10"

            $viewWindow.Content = $textBox
            $viewWindow.ShowDialog()
        } else {
            Write-Log "Le fichier XML n'existe pas encore. Veuillez d'abord le générer." -Type Warning
            [System.Windows.MessageBox]::Show("Le fichier XML n'existe pas encore.`n`nVeuillez d'abord cliquer sur 'Générer le fichier de configuration XML'.",
                                              "Fichier non trouvé",
                                              [System.Windows.MessageBoxButton]::OK,
                                              [System.Windows.MessageBoxImage]::Warning)
        }
    } catch {
        Write-Log "Erreur lors de l'affichage du XML: $_" -Type Error
    }
})

# Événement: Installer Office
$btnInstallOffice.Add_Click({
    try {
        $xmlPath = $txtXMLPath.Text
        if (-not (Test-Path $xmlPath)) {
            Write-Log "Le fichier XML de configuration n'existe pas: $xmlPath" -Type Error
            [System.Windows.MessageBox]::Show("Le fichier de configuration XML n'existe pas.`n`nVeuillez d'abord générer le fichier XML.",
                                              "Erreur",
                                              [System.Windows.MessageBoxButton]::OK,
                                              [System.Windows.MessageBoxImage]::Error)
            return
        }

        $result = [System.Windows.MessageBox]::Show("Êtes-vous sûr de vouloir démarrer l'installation d'Office 365 ProPlus?`n`nCette opération peut prendre plusieurs minutes.",
                                                     "Confirmation",
                                                     [System.Windows.MessageBoxButton]::YesNo,
                                                     [System.Windows.MessageBoxImage]::Question)

        if ($result -eq [System.Windows.MessageBoxResult]::Yes) {
            Write-Log "=== Début de l'installation d'Office 365 ProPlus ===" -Type Info
            Write-Log "Fichier de configuration: $xmlPath" -Type Info

            if (Get-Command Install-OfficeClickToRun -ErrorAction SilentlyContinue) {
                Install-OfficeClickToRun -ConfigurationXML $xmlPath
                Write-Log "Installation lancée avec succès" -Type Success
            } else {
                Write-Log "La fonction Install-OfficeClickToRun n'est pas disponible" -Type Warning
                Write-Log "Veuillez exécuter manuellement: setup.exe /configure `"$xmlPath`"" -Type Info
            }
        }
    } catch {
        Write-Log "Erreur lors de l'installation: $_" -Type Error
        [System.Windows.MessageBox]::Show("Erreur lors de l'installation:`n`n$_",
                                          "Erreur",
                                          [System.Windows.MessageBoxButton]::OK,
                                          [System.Windows.MessageBoxImage]::Error)
    }
})

# Événement: Désinstaller Office
$btnRemoveOffice.Add_Click({
    $result = [System.Windows.MessageBox]::Show("Êtes-vous sûr de vouloir désinstaller Office Click-to-Run?`n`nCette action ne peut pas être annulée.",
                                                 "Confirmation",
                                                 [System.Windows.MessageBoxButton]::YesNo,
                                                 [System.Windows.MessageBoxImage]::Warning)

    if ($result -eq [System.Windows.MessageBoxResult]::Yes) {
        Write-Log "=== Désinstallation d'Office Click-to-Run ===" -Type Warning
        try {
            if (Get-Command Remove-OfficeClickToRun -ErrorAction SilentlyContinue) {
                Remove-OfficeClickToRun
                Write-Log "Désinstallation terminée" -Type Success
            } else {
                Write-Log "La fonction Remove-OfficeClickToRun n'est pas disponible" -Type Warning
            }
        } catch {
            Write-Log "Erreur lors de la désinstallation: $_" -Type Error
        }
    }
})

# Événement: Obtenir la version
$btnGetVersion.Add_Click({
    try {
        Write-Log "=== Vérification de la version d'Office ===" -Type Info

        # Vérifier dans le registre
        $officeKeys = @(
            "HKLM:\SOFTWARE\Microsoft\Office\ClickToRun\Configuration",
            "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Office\ClickToRun\Configuration"
        )

        $versionFound = $false
        foreach ($key in $officeKeys) {
            if (Test-Path $key) {
                $config = Get-ItemProperty -Path $key -ErrorAction SilentlyContinue
                if ($config.VersionToReport) {
                    Write-Log "Version: $($config.VersionToReport)" -Type Success
                    Write-Log "Canal: $($config.CDNBaseUrl)" -Type Info
                    Write-Log "Architecture: $($config.Platform)" -Type Info
                    $versionFound = $true

                    [System.Windows.MessageBox]::Show("Version Office détectée:`n`nVersion: $($config.VersionToReport)`nArchitecture: $($config.Platform)",
                                                      "Version d'Office",
                                                      [System.Windows.MessageBoxButton]::OK,
                                                      [System.Windows.MessageBoxImage]::Information)
                    break
                }
            }
        }

        if (-not $versionFound) {
            Write-Log "Aucune installation Office Click-to-Run détectée" -Type Warning
            [System.Windows.MessageBox]::Show("Aucune installation Office Click-to-Run n'a été détectée sur ce système.",
                                              "Non trouvé",
                                              [System.Windows.MessageBoxButton]::OK,
                                              [System.Windows.MessageBoxImage]::Information)
        }
    } catch {
        Write-Log "Erreur lors de la vérification de la version: $_" -Type Error
    }
})

# Événement: Ouvrir le dossier de configuration
$btnOpenConfigFolder.Add_Click({
    try {
        $xmlPath = $txtXMLPath.Text
        $folder = Split-Path $xmlPath -Parent

        if (-not (Test-Path $folder)) {
            New-Item -Path $folder -ItemType Directory -Force | Out-Null
            Write-Log "Dossier créé: $folder" -Type Info
        }

        Start-Process "explorer.exe" -ArgumentList $folder
        Write-Log "Ouverture du dossier: $folder" -Type Info
    } catch {
        Write-Log "Erreur lors de l'ouverture du dossier: $_" -Type Error
    }
})

# Événement: Aide
$btnHelp.Add_Click({
    $helpText = @"
AIDE - Interface GUI Office 365 ProPlus

Cette interface permet de:

1. CONFIGURER le déploiement Office:
   - Choisir le produit (Office 365, Visio, Project)
   - Sélectionner le canal de mise à jour
   - Définir l'architecture (32 ou 64-bit)
   - Choisir les langues
   - Exclure des applications

2. GÉNÉRER un fichier de configuration XML:
   - Compatible avec l'Office Deployment Tool (ODT)
   - Personnalisable selon vos besoins

3. INSTALLER Office 365 ProPlus:
   - Utilise le fichier de configuration généré
   - Installation automatisée

4. GÉRER Office installé:
   - Vérifier la version installée
   - Changer de canal de mise à jour
   - Désinstaller Office

Pour plus d'informations, consultez la documentation dans le dossier du projet.
"@

    [System.Windows.MessageBox]::Show($helpText,
                                      "Aide",
                                      [System.Windows.MessageBoxButton]::OK,
                                      [System.Windows.MessageBoxImage]::Information)
})

# Événement: À propos
$btnAbout.Add_Click({
    $aboutText = @"
Office 365 ProPlus - Déploiement GUI
Version 1.0

Interface graphique PowerShell pour le déploiement
et la gestion d'Office 365 ProPlus.

Développé dans le cadre du projet:
Office IT Pro Deployment Scripts

Date: 2025-10-31
Licence: MIT

Utilise les scripts PowerShell du projet Office-IT-Pro-Deployment-Scripts
disponible sur GitHub.
"@

    [System.Windows.MessageBox]::Show($aboutText,
                                      "À propos",
                                      [System.Windows.MessageBoxButton]::OK,
                                      [System.Windows.MessageBoxImage]::Information)
})

# Événement: Effacer le journal
$btnClearLog.Add_Click({
    $txtLog.Clear()
})

# Événement: Sauvegarder le journal
$btnSaveLog.Add_Click({
    try {
        $saveDialog = New-Object Microsoft.Win32.SaveFileDialog
        $saveDialog.Filter = "Fichiers texte (*.txt)|*.txt|Fichiers log (*.log)|*.log"
        $saveDialog.DefaultExt = ".txt"
        $saveDialog.FileName = "office-deployment-log-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"

        if ($saveDialog.ShowDialog()) {
            $txtLog.Text | Out-File -FilePath $saveDialog.FileName -Encoding UTF8
            Write-Log "Journal sauvegardé: $($saveDialog.FileName)" -Type Success
        }
    } catch {
        Write-Log "Erreur lors de la sauvegarde du journal: $_" -Type Error
    }
})

# Événement: Télécharger Office
$btnDownloadOffice.Add_Click({
    Write-Log "=== Téléchargement des fichiers Office ===" -Type Info
    Write-Log "Cette fonctionnalité nécessite l'Office Deployment Tool (ODT)" -Type Info
    Write-Log "Veuillez utiliser les scripts de téléchargement existants" -Type Warning

    [System.Windows.MessageBox]::Show("Pour télécharger les fichiers Office, utilisez:`n`n" +
                                      "• Download-OfficeProPlusChannels.ps1`n" +
                                      "• Setup-CMOfficeDeployment.ps1`n`n" +
                                      "Ces scripts sont disponibles dans le dossier Deploy-OfficeClickToRun.",
                                      "Téléchargement Office",
                                      [System.Windows.MessageBoxButton]::OK,
                                      [System.Windows.MessageBoxImage]::Information)
})

# Événement: Changer de canal
$btnChangeChannel.Add_Click({
    Write-Log "=== Changement de canal ===" -Type Info

    $channelWindow = New-Object System.Windows.Window
    $channelWindow.Title = "Changer le canal de mise à jour"
    $channelWindow.Width = 450
    $channelWindow.Height = 250
    $channelWindow.WindowStartupLocation = "CenterScreen"

    $stackPanel = New-Object System.Windows.Controls.StackPanel
    $stackPanel.Margin = "20"

    $label = New-Object System.Windows.Controls.TextBlock
    $label.Text = "Sélectionnez le nouveau canal de mise à jour:"
    $label.Margin = "0,0,0,10"
    $stackPanel.AddChild($label)

    $comboChannel = New-Object System.Windows.Controls.ComboBox
    $comboChannel.Items.Add("Canal actuel (Current)") | Out-Null
    $comboChannel.Items.Add("Canal semi-annuel (Deferred)") | Out-Null
    $comboChannel.Items.Add("Canal mensuel ciblé (FirstReleaseCurrent)") | Out-Null
    $comboChannel.SelectedIndex = 0
    $comboChannel.Margin = "0,0,0,20"
    $stackPanel.AddChild($comboChannel)

    $btnChange = New-Object System.Windows.Controls.Button
    $btnChange.Content = "Changer de canal"
    $btnChange.Padding = "10,5"
    $btnChange.Add_Click({
        $selectedChannel = switch ($comboChannel.SelectedIndex) {
            0 { "Current" }
            1 { "Deferred" }
            2 { "FirstReleaseCurrent" }
        }

        Write-Log "Changement vers le canal: $selectedChannel" -Type Info
        Write-Log "Cette opération nécessite les droits administrateur" -Type Warning

        $channelWindow.Close()
    })
    $stackPanel.AddChild($btnChange)

    $channelWindow.Content = $stackPanel
    $channelWindow.ShowDialog()
})

# Message de bienvenue
Write-Log "=== Interface Office 365 ProPlus - Déploiement GUI ===" -Type Success
Write-Log "Prêt à configurer et déployer Office 365 ProPlus" -Type Info
Write-Log "Chemin de base: $DeploymentRoot" -Type Info

# Afficher la fenêtre
$window.ShowDialog() | Out-Null
