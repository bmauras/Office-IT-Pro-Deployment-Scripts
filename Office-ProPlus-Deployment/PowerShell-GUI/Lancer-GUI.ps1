<#
.SYNOPSIS
    Lanceur pour l'interface graphique de déploiement Office 365
.DESCRIPTION
    Script simple pour lancer l'interface graphique PowerShell
#>

# Définir le chemin du script GUI
$ScriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$GUIScript = Join-Path $ScriptPath "Office-Deployment-GUI.ps1"

# Vérifier si le script existe
if (-not (Test-Path $GUIScript)) {
    Write-Host "Erreur: Le script GUI n'a pas été trouvé à $GUIScript" -ForegroundColor Red
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}

# Lancer l'interface graphique
Write-Host "Lancement de l'interface graphique Office 365 ProPlus..." -ForegroundColor Green
Write-Host ""

try {
    & $GUIScript
} catch {
    Write-Host "Erreur lors du lancement de l'interface: $_" -ForegroundColor Red
    Read-Host "Appuyez sur Entrée pour quitter"
    exit 1
}
