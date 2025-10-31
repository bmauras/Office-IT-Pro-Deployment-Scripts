# Interface Graphique PowerShell - Office 365 ProPlus Déploiement

## 📋 Description

Interface graphique PowerShell moderne utilisant WPF pour faciliter le déploiement et la gestion d'Office 365 ProPlus. Cette interface offre une expérience utilisateur intuitive pour configurer, générer et déployer Office 365 dans un environnement d'entreprise.

## ✨ Fonctionnalités

### Configuration du Déploiement
- **Sélection de produits**: Office 365 ProPlus, Office 365 Business, Visio Pro, Project Pro
- **Canaux de mise à jour**:
  - Canal actuel (Current Channel)
  - Canal semi-annuel (Semi-Annual Channel)
  - Canal mensuel ciblé (Monthly Enterprise Channel)
- **Architecture**: 32-bit ou 64-bit
- **Langues multiples**: Français, Anglais, Espagnol, Allemand avec détection automatique
- **Exclusion d'applications**: Access, OneDrive, Publisher, Skype, Teams

### Génération de Configuration
- Génération automatique de fichiers XML compatibles ODT (Office Deployment Tool)
- Visualisation du XML généré
- Personnalisation avancée des options d'installation

### Installation et Gestion
- Installation automatisée d'Office 365 ProPlus
- Désinstallation d'Office Click-to-Run
- Vérification de la version installée
- Changement de canal de mise à jour

### Interface Utilisateur
- Design moderne avec thème Microsoft
- Journal d'activité en temps réel
- Sauvegarde des journaux
- Navigation par onglets

## 🚀 Démarrage Rapide

### Prérequis

- **Windows 10/11** ou **Windows Server 2016+**
- **PowerShell 5.0** ou supérieur
- **Droits administrateur** (recommandé pour l'installation)
- **.NET Framework 4.5+** (généralement préinstallé)

### Méthode 1: Double-clic (Recommandé)

1. Naviguez vers le dossier `PowerShell-GUI`
2. Double-cliquez sur `Lancer-GUI.bat`
3. L'interface graphique s'ouvrira automatiquement

### Méthode 2: PowerShell

```powershell
# Naviguez vers le dossier
cd "Office-ProPlus-Deployment\PowerShell-GUI"

# Lancez l'interface
.\Lancer-GUI.ps1

# Ou directement
.\Office-Deployment-GUI.ps1
```

### Méthode 3: Depuis un autre script

```powershell
# Dot-source le script pour intégration
. ".\Office-ProPlus-Deployment\PowerShell-GUI\Office-Deployment-GUI.ps1"
```

## 📖 Guide d'Utilisation

### 1. Configuration de Base

1. **Onglet Configuration**:
   - Sélectionnez le produit Office désiré
   - Choisissez le canal de mise à jour
   - Sélectionnez l'architecture (32 ou 64-bit)
   - Cochez les langues à installer
   - Excluez les applications non désirées

2. **Onglet Options Avancées**:
   - Configurez les options d'installation
   - Définissez le niveau de journalisation
   - Spécifiez le chemin du fichier XML

### 2. Génération du Fichier XML

1. Cliquez sur **"Générer le fichier de configuration XML"**
2. Le fichier sera créé à l'emplacement spécifié
3. Utilisez **"Afficher le XML généré"** pour vérifier

### 3. Installation d'Office

1. Assurez-vous que le fichier XML est généré
2. Cliquez sur **"Installer Office 365 ProPlus"**
3. Confirmez l'installation
4. Suivez la progression dans le journal

### 4. Gestion d'Office Installé

- **Vérifier la version**: Obtient les informations sur Office installé
- **Changer de canal**: Modifie le canal de mise à jour
- **Désinstaller**: Supprime Office Click-to-Run

## 🔧 Intégration avec les Scripts Existants

L'interface GUI utilise les scripts PowerShell existants du projet:

```powershell
# Scripts chargés automatiquement
. "Deploy-OfficeClickToRun\Generate-ODTConfigurationXML.ps1"
. "Deploy-OfficeClickToRun\Edit-OfficeConfigurationFile.ps1"
. "Deploy-OfficeClickToRun\Install-OfficeClickToRun.ps1"
. "Deploy-OfficeClickToRun\SharedFunctions.ps1"
```

## 📁 Structure des Fichiers

```
PowerShell-GUI/
│
├── Office-Deployment-GUI.ps1    # Interface graphique principale (WPF)
├── Lancer-GUI.ps1               # Lanceur PowerShell
├── Lancer-GUI.bat               # Lanceur Batch (double-clic)
└── README.md                    # Documentation
```

## 🎨 Captures d'Écran

### Onglet Configuration
Interface permettant de configurer tous les paramètres du déploiement Office.

### Onglet Options Avancées
Options détaillées pour personnaliser l'installation.

### Onglet Actions
Actions rapides pour générer, installer et gérer Office.

## ⚙️ Configuration XML Générée

Exemple de fichier XML généré:

```xml
<Configuration>
  <Add OfficeClientEdition="64" Channel="Current">
    <Product ID="O365ProPlusRetail">
      <Language ID="fr-fr" />
      <Language ID="en-us" />
      <ExcludeApp ID="Teams" />
    </Product>
  </Add>
  <Updates Enabled="true" />
  <RemoveMSI />
  <Display Level="None" AcceptEULA="true" />
</Configuration>
```

## 🔐 Droits Administrateur

Certaines opérations nécessitent des droits administrateur:
- Installation d'Office
- Désinstallation d'Office
- Changement de canal de mise à jour

Pour lancer avec droits administrateur:

```powershell
# Clic droit sur Lancer-GUI.bat -> "Exécuter en tant qu'administrateur"

# Ou depuis PowerShell
Start-Process PowerShell -Verb RunAs -ArgumentList "-File `"$PWD\Lancer-GUI.ps1`""
```

## 🐛 Dépannage

### L'interface ne s'ouvre pas
- Vérifiez que PowerShell 5.0+ est installé: `$PSVersionTable.PSVersion`
- Vérifiez la politique d'exécution: `Get-ExecutionPolicy`
- Changez si nécessaire: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass`

### Erreur "Impossible de charger certaines fonctions"
- Assurez-vous que les scripts PowerShell sont présents dans `Deploy-OfficeClickToRun`
- Vérifiez la structure du projet

### Installation échoue
- Lancez l'interface avec droits administrateur
- Vérifiez le fichier XML généré
- Consultez le journal d'activité pour les détails

### Erreur WPF / XAML
- Assurez-vous que .NET Framework 4.5+ est installé
- Redémarrez la session PowerShell

## 📝 Journal d'Activité

Le journal intégré affiche:
- ✅ **Succès** (vert): Opérations réussies
- ℹ️ **Info** (bleu): Informations générales
- ⚠️ **Warning** (orange): Avertissements
- ❌ **Erreur** (rouge): Erreurs

Actions disponibles:
- **Effacer le journal**: Vide le journal actuel
- **Sauvegarder le journal**: Exporte vers un fichier .txt/.log

## 🔗 Intégration SCCM

Pour utiliser avec SCCM:

```powershell
# Générez d'abord le XML via l'interface
# Puis utilisez les scripts SCCM existants:

. ".\Office-ProPlus-Deployment\Setup-CMOfficeDeployment\Setup-CMOfficeDeployment.ps1"

# Créer le package SCCM avec le XML généré
Create-CMOfficePackage -Channels Deferred -OfficeSourceFilesPath "C:\OfficeDeployment"
```

## 🌐 Support Multilingue

Langues supportées dans l'interface:
- 🇫🇷 Français (fr-fr)
- 🇬🇧 Anglais (en-us)
- 🇪🇸 Espagnol (es-es)
- 🇩🇪 Allemand (de-de)

Pour ajouter d'autres langues, modifiez la section "Langues" dans le XAML.

## 🔄 Mise à Jour

Pour mettre à jour l'interface:

1. Téléchargez la dernière version du script
2. Remplacez `Office-Deployment-GUI.ps1`
3. Relancez l'interface

## 📦 Avantages par rapport aux interfaces C#

| Fonctionnalité | GUI PowerShell | GUI C# (WPF) | Web Portal |
|----------------|----------------|--------------|------------|
| Installation requise | ❌ Non | ✅ Oui (compilation) | ✅ Oui (IIS) |
| Modification facile | ✅ Oui | ❌ Non (recompilation) | ⚠️ Moyen |
| Intégration scripts PS | ✅ Native | ⚠️ Via interop | ⚠️ Via API |
| Déploiement | ✅ Simple | ⚠️ Complexe | ⚠️ Complexe |
| Maintenance | ✅ Facile | ⚠️ Difficile | ⚠️ Difficile |

## 🤝 Contribution

Cette interface s'intègre avec le projet **Office-IT-Pro-Deployment-Scripts**.

Pour contribuer:
1. Forkez le projet
2. Créez une branche pour vos modifications
3. Testez l'interface
4. Soumettez une pull request

## 📄 Licence

Ce projet utilise la licence MIT, comme le projet parent Office-IT-Pro-Deployment-Scripts.

## 📞 Support

Pour obtenir de l'aide:
1. Consultez la documentation dans le dossier parent
2. Vérifiez les logs dans le journal d'activité
3. Ouvrez une issue sur le repository GitHub

## 🎯 Cas d'Usage

### Scénario 1: Déploiement Standard
```
1. Ouvrir l'interface
2. Sélectionner "Office 365 ProPlus"
3. Choisir "Canal actuel" + "64-bit"
4. Sélectionner "Français" + "Anglais"
5. Générer le XML
6. Installer
```

### Scénario 2: Déploiement Personnalisé
```
1. Onglet Configuration: Visio Pro, Canal semi-annuel, 32-bit
2. Onglet Options: Exclure Teams et OneDrive
3. Options avancées: Installation silencieuse activée
4. Générer XML personnalisé
5. Vérifier le XML avant installation
6. Déployer
```

### Scénario 3: Migration de Canal
```
1. Obtenir la version actuelle
2. Onglet Actions: "Changer le canal de mise à jour"
3. Sélectionner le nouveau canal
4. Appliquer les modifications
5. Vérifier dans le journal
```

## 🚀 Fonctionnalités Futures

- [ ] Support pour les déploiements distants
- [ ] Intégration avec Active Directory
- [ ] Planification des installations
- [ ] Rapports de déploiement
- [ ] Mode dark/light
- [ ] Export de configuration en JSON
- [ ] Templates de déploiement prédéfinis

## 📚 Ressources Supplémentaires

- [Office Deployment Tool](https://www.microsoft.com/en-us/download/details.aspx?id=49117)
- [Documentation Office 365 ProPlus](https://docs.microsoft.com/en-us/deployoffice/)
- [Configuration XML Reference](https://docs.microsoft.com/en-us/deployoffice/office-deployment-tool-configuration-options)

---

**Version**: 1.0
**Date**: 2025-10-31
**Auteur**: Office IT Pro Deployment Scripts Project
