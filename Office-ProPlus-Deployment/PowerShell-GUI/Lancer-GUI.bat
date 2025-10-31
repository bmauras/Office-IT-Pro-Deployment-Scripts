@echo off
REM Lanceur batch pour l'interface graphique Office 365 ProPlus

echo ========================================
echo Lancement de l'interface graphique
echo Office 365 ProPlus - Deploiement
echo ========================================
echo.

REM Vérifier les droits administrateur
net session >nul 2>&1
if %errorLevel% == 0 (
    echo Execution avec droits administrateur...
    echo.
) else (
    echo ATTENTION: Execution sans droits administrateur
    echo Certaines fonctionnalites peuvent etre limitees
    echo.
)

REM Lancer PowerShell avec le script
powershell.exe -ExecutionPolicy Bypass -File "%~dp0Lancer-GUI.ps1"

if %errorLevel% NEQ 0 (
    echo.
    echo Une erreur s'est produite lors du lancement.
    pause
)
