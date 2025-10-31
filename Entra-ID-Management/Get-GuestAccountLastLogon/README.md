# Get-GuestAccountLastLogon

## Overview
This PowerShell script retrieves all guest user accounts from Microsoft Entra ID (formerly Azure Active Directory) and displays their last sign-in activity, including both interactive and non-interactive sign-ins.

## Features
- **Automatic Module Installation**: Automatically installs and imports the Microsoft Graph PowerShell SDK if not already present
- **Comprehensive Sign-In Data**: Retrieves both interactive and non-interactive sign-in timestamps
- **Flexible Filtering**: Filter results by inactivity period or exclude accounts that have never signed in
- **CSV Export**: Export results to a CSV file for further analysis and reporting
- **Detailed Statistics**: Displays summary statistics including enabled/disabled accounts, never signed-in accounts, and activity metrics
- **Progress Tracking**: Shows progress while processing large numbers of guest accounts

## Prerequisites

### Required Permissions
To run this script, you need:
- **Entra ID Roles**: Global Reader, User Administrator, or higher
- **Microsoft Graph API Permissions**:
  - `User.Read.All` or `User.ReadWrite.All` - To read user profiles
  - `AuditLog.Read.All` - To read sign-in activity logs

### PowerShell Requirements
- PowerShell 5.1 or later (PowerShell 7+ recommended)
- Internet connection to install modules and connect to Microsoft Graph
- Administrator rights to install PowerShell modules (if not already installed)

## Installation

1. Download the script to your local machine:
   ```powershell
   # Clone the repository or download the script file
   git clone https://github.com/OfficeDev/Office-IT-Pro-Deployment-Scripts.git
   ```

2. Navigate to the script directory:
   ```powershell
   cd Office-IT-Pro-Deployment-Scripts/Entra-ID-Management/Get-GuestAccountLastLogon
   ```

3. The script will automatically install the required Microsoft Graph modules when run for the first time.

## Usage

### Basic Usage
Display all guest accounts and their last logon timestamps in the console:
```powershell
.\Get-GuestAccountLastLogon.ps1
```

### Export to CSV
Export all guest accounts and their last logon timestamps to a CSV file:
```powershell
.\Get-GuestAccountLastLogon.ps1 -ExportPath "C:\Reports\GuestAccounts.csv"
```

### Filter Inactive Accounts
Show only guest accounts that haven't signed in for 90 days or more:
```powershell
.\Get-GuestAccountLastLogon.ps1 -ExportPath "C:\Reports\InactiveGuests.csv" -DaysInactive 90
```

### Exclude Never Signed-In Accounts
Display only guest accounts that have signed in at least once:
```powershell
.\Get-GuestAccountLastLogon.ps1 -IncludeNeverSignedIn $false
```

### Combined Filters
Find inactive guests (180+ days) and export to CSV:
```powershell
.\Get-GuestAccountLastLogon.ps1 -ExportPath "C:\Reports\InactiveGuests_180days.csv" -DaysInactive 180 -IncludeNeverSignedIn $true
```

## Parameters

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `ExportPath` | String | No | - | The file path where the CSV report will be saved. If not specified, results are only displayed in the console. |
| `IncludeNeverSignedIn` | Boolean | No | `$true` | Include guest accounts that have never signed in. Set to `$false` to exclude them. |
| `DaysInactive` | Integer | No | - | Filter to show only guest accounts that haven't signed in for the specified number of days. |

## Output

### Console Output
The script displays:
- Connection status and tenant information
- Progress indicator while processing accounts
- Table view of guest accounts with key information
- Summary statistics including:
  - Total guest accounts
  - Enabled vs. disabled accounts
  - Accounts that never signed in
  - Accounts active in the last 30 and 90 days

### CSV Export
The exported CSV file includes the following columns:
- **DisplayName**: The guest user's display name
- **UserPrincipalName**: The guest user's UPN
- **Email**: The guest user's email address
- **AccountEnabled**: Whether the account is enabled (True/False)
- **CreatedDateTime**: When the guest account was created
- **LastInteractiveSignIn**: Timestamp of last interactive sign-in
- **LastNonInteractiveSignIn**: Timestamp of last non-interactive sign-in (e.g., service principal)
- **LastSuccessfulSignIn**: The most recent sign-in (interactive or non-interactive)
- **DaysSinceLastSignIn**: Number of days since last sign-in (or "Never")
- **UserType**: Always "Guest" for this report

## Common Use Cases

### 1. Security Audit
Identify guest accounts that have never signed in or haven't been used recently:
```powershell
.\Get-GuestAccountLastLogon.ps1 -ExportPath "C:\Audit\GuestAudit.csv" -DaysInactive 90
```

### 2. Compliance Reporting
Generate a complete report of all guest accounts for compliance purposes:
```powershell
.\Get-GuestAccountLastLogon.ps1 -ExportPath "C:\Compliance\AllGuests_$(Get-Date -Format 'yyyyMMdd').csv"
```

### 3. Cleanup Planning
Find inactive guest accounts for potential removal:
```powershell
.\Get-GuestAccountLastLogon.ps1 -ExportPath "C:\Cleanup\InactiveGuests_180days.csv" -DaysInactive 180
```

### 4. Active Guest Monitoring
Monitor recently active guest accounts only:
```powershell
.\Get-GuestAccountLastLogon.ps1 -IncludeNeverSignedIn $false
```

## Troubleshooting

### Issue: "Insufficient privileges to complete the operation"
**Solution**: Ensure you have the required Entra ID role (Global Reader or higher) and have consented to the necessary Microsoft Graph permissions.

### Issue: "Module not found" errors
**Solution**: Run PowerShell as Administrator to allow module installation, or manually install the required modules:
```powershell
Install-Module -Name Microsoft.Graph.Authentication -Scope CurrentUser -Force
Install-Module -Name Microsoft.Graph.Users -Scope CurrentUser -Force
```

### Issue: "Access Denied" when exporting to CSV
**Solution**: Ensure you have write permissions to the specified export path and that the file is not currently open in another application.

### Issue: Connection timeout or slow performance
**Solution**:
- Check your internet connection
- For tenants with many guest users, the script may take several minutes to complete
- Consider using filters to reduce the dataset size

## Security Considerations

- **Credential Storage**: The script uses Microsoft Graph authentication with device code flow or browser-based authentication. Credentials are not stored by the script.
- **Least Privilege**: Request only the minimum required permissions (`User.Read.All` and `AuditLog.Read.All`).
- **Audit Trail**: Script execution creates audit logs in Entra ID that can be reviewed by administrators.
- **Data Handling**: Exported CSV files may contain sensitive information. Store them securely and delete when no longer needed.

## Best Practices

1. **Regular Execution**: Schedule regular execution of this script (e.g., monthly) to maintain visibility of guest account activity.
2. **Version Control**: Keep CSV exports with dated filenames for historical comparison.
3. **Automation**: Consider integrating with Azure Automation or scheduled tasks for automated reporting.
4. **Review Process**: Establish a process to review inactive guest accounts and determine if they should be disabled or removed.
5. **Documentation**: Document the purpose of each guest account to facilitate future reviews.

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-10-31 | Initial release |

## Support

For issues, questions, or contributions, please visit:
- GitHub Issues: [Office-IT-Pro-Deployment-Scripts Issues](https://github.com/OfficeDev/Office-IT-Pro-Deployment-Scripts/issues)

## License

This script is provided under the MIT License. See the [LICENSE](../../LICENSE) file in the repository root for details.

## Related Resources

- [Microsoft Graph PowerShell SDK Documentation](https://learn.microsoft.com/en-us/powershell/microsoftgraph/)
- [Microsoft Entra ID Documentation](https://learn.microsoft.com/en-us/entra/identity/)
- [Manage Guest Access in Microsoft Entra ID](https://learn.microsoft.com/en-us/entra/external-id/what-is-b2b)
- [Sign-in Activity Reports](https://learn.microsoft.com/en-us/entra/identity/monitoring-health/concept-sign-ins)
