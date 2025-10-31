<#
.SYNOPSIS
    Gets the last logon timestamp of all Guest Accounts in Entra ID (Azure AD).

.DESCRIPTION
    This script retrieves all guest user accounts from Entra ID (formerly Azure AD) and displays
    their last sign-in activity including both interactive and non-interactive sign-ins.
    The results can be exported to a CSV file for further analysis.

.PARAMETER ExportPath
    Optional. The file path where the CSV report will be saved.
    If not specified, results will only be displayed in the console.

.PARAMETER IncludeNeverSignedIn
    Optional. Include guest accounts that have never signed in. Default is $true.

.PARAMETER DaysInactive
    Optional. Filter to show only guest accounts that haven't signed in for the specified number of days.

.EXAMPLE
    .\Get-GuestAccountLastLogon.ps1
    Displays all guest accounts and their last logon timestamps in the console.

.EXAMPLE
    .\Get-GuestAccountLastLogon.ps1 -ExportPath "C:\Reports\GuestAccounts.csv"
    Exports all guest accounts and their last logon timestamps to a CSV file.

.EXAMPLE
    .\Get-GuestAccountLastLogon.ps1 -ExportPath "C:\Reports\InactiveGuests.csv" -DaysInactive 90
    Exports guest accounts that haven't signed in for 90 days or more.

.EXAMPLE
    .\Get-GuestAccountLastLogon.ps1 -IncludeNeverSignedIn $false
    Displays only guest accounts that have signed in at least once.

.NOTES
    Author: Office IT Pro Deployment Scripts
    Date: October 31, 2025
    Version: 1.0

    Requirements:
    - Microsoft.Graph PowerShell SDK module (will auto-install if not present)
    - Appropriate permissions in Entra ID:
      * User.Read.All or User.ReadWrite.All
      * AuditLog.Read.All (for sign-in activity)
    - Global Reader, User Administrator, or higher role in Entra ID

.LINK
    https://github.com/OfficeDev/Office-IT-Pro-Deployment-Scripts
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory=$false)]
    [string]$ExportPath,

    [Parameter(Mandatory=$false)]
    [bool]$IncludeNeverSignedIn = $true,

    [Parameter(Mandatory=$false)]
    [int]$DaysInactive
)

# Function to check and install required modules
function Install-RequiredModule {
    param(
        [string]$ModuleName
    )

    Write-Host "Checking for $ModuleName module..." -ForegroundColor Cyan

    if (Get-Module -ListAvailable -Name $ModuleName) {
        Write-Host "$ModuleName module is already installed." -ForegroundColor Green
        Import-Module $ModuleName -ErrorAction Stop
    }
    else {
        Write-Host "$ModuleName module not found. Installing..." -ForegroundColor Yellow
        try {
            Install-Module -Name $ModuleName -Scope CurrentUser -Force -AllowClobber
            Import-Module $ModuleName -ErrorAction Stop
            Write-Host "$ModuleName module installed successfully." -ForegroundColor Green
        }
        catch {
            Write-Error "Failed to install $ModuleName module: $_"
            exit 1
        }
    }
}

# Function to connect to Microsoft Graph
function Connect-ToMicrosoftGraph {
    Write-Host "`nConnecting to Microsoft Graph..." -ForegroundColor Cyan

    try {
        # Define required scopes
        $Scopes = @(
            "User.Read.All",
            "AuditLog.Read.All"
        )

        # Connect to Microsoft Graph
        Connect-MgGraph -Scopes $Scopes -ErrorAction Stop

        # Get and display the current context
        $context = Get-MgContext
        Write-Host "Successfully connected to Microsoft Graph!" -ForegroundColor Green
        Write-Host "  Tenant ID: $($context.TenantId)" -ForegroundColor Gray
        Write-Host "  Account: $($context.Account)" -ForegroundColor Gray
        Write-Host ""
    }
    catch {
        Write-Error "Failed to connect to Microsoft Graph: $_"
        exit 1
    }
}

# Function to get guest users with sign-in activity
function Get-GuestUsersWithSignInActivity {
    Write-Host "Retrieving guest user accounts from Entra ID..." -ForegroundColor Cyan

    try {
        # Get all guest users
        $guestUsers = Get-MgUser -Filter "userType eq 'Guest'" -All -Property Id,DisplayName,UserPrincipalName,Mail,AccountEnabled,CreatedDateTime,SignInActivity -ErrorAction Stop

        Write-Host "Found $($guestUsers.Count) guest user accounts." -ForegroundColor Green

        if ($guestUsers.Count -eq 0) {
            Write-Warning "No guest users found in the tenant."
            return @()
        }

        # Create array to store results
        $results = @()
        $counter = 0

        Write-Host "`nProcessing guest user accounts..." -ForegroundColor Cyan

        foreach ($user in $guestUsers) {
            $counter++
            Write-Progress -Activity "Processing guest users" -Status "Processing $counter of $($guestUsers.Count)" -PercentComplete (($counter / $guestUsers.Count) * 100)

            # Get sign-in activity
            $lastInteractiveSignIn = $null
            $lastNonInteractiveSignIn = $null
            $lastSuccessfulSignIn = $null

            if ($user.SignInActivity) {
                $lastInteractiveSignIn = $user.SignInActivity.LastSignInDateTime
                $lastNonInteractiveSignIn = $user.SignInActivity.LastNonInteractiveSignInDateTime

                # Determine the most recent sign-in
                if ($lastInteractiveSignIn -and $lastNonInteractiveSignIn) {
                    $lastSuccessfulSignIn = if ($lastInteractiveSignIn -gt $lastNonInteractiveSignIn) { $lastInteractiveSignIn } else { $lastNonInteractiveSignIn }
                }
                elseif ($lastInteractiveSignIn) {
                    $lastSuccessfulSignIn = $lastInteractiveSignIn
                }
                elseif ($lastNonInteractiveSignIn) {
                    $lastSuccessfulSignIn = $lastNonInteractiveSignIn
                }
            }

            # Calculate days since last sign-in
            $daysSinceLastSignIn = "Never"
            if ($lastSuccessfulSignIn) {
                $timeSpan = (Get-Date) - [DateTime]$lastSuccessfulSignIn
                $daysSinceLastSignIn = [math]::Round($timeSpan.TotalDays)
            }

            # Apply filters
            $includeUser = $true

            # Filter by DaysInactive parameter
            if ($PSBoundParameters.ContainsKey('DaysInactive')) {
                if ($daysSinceLastSignIn -eq "Never") {
                    $includeUser = $true  # Never signed in users are considered inactive
                }
                elseif ($daysSinceLastSignIn -lt $DaysInactive) {
                    $includeUser = $false
                }
            }

            # Filter by IncludeNeverSignedIn parameter
            if (-not $IncludeNeverSignedIn -and $daysSinceLastSignIn -eq "Never") {
                $includeUser = $false
            }

            if ($includeUser) {
                # Create custom object with user details
                $userObject = [PSCustomObject]@{
                    DisplayName = $user.DisplayName
                    UserPrincipalName = $user.UserPrincipalName
                    Email = $user.Mail
                    AccountEnabled = $user.AccountEnabled
                    CreatedDateTime = $user.CreatedDateTime
                    LastInteractiveSignIn = if ($lastInteractiveSignIn) { $lastInteractiveSignIn } else { "Never" }
                    LastNonInteractiveSignIn = if ($lastNonInteractiveSignIn) { $lastNonInteractiveSignIn } else { "Never" }
                    LastSuccessfulSignIn = if ($lastSuccessfulSignIn) { $lastSuccessfulSignIn } else { "Never" }
                    DaysSinceLastSignIn = $daysSinceLastSignIn
                    UserType = "Guest"
                }

                $results += $userObject
            }
        }

        Write-Progress -Activity "Processing guest users" -Completed

        return $results
    }
    catch {
        Write-Error "Failed to retrieve guest users: $_"
        return @()
    }
}

# Main script execution
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "  Entra ID Guest Account Last Logon Report" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host ""

# Check and install required modules
Install-RequiredModule -ModuleName "Microsoft.Graph.Authentication"
Install-RequiredModule -ModuleName "Microsoft.Graph.Users"

# Connect to Microsoft Graph
Connect-ToMicrosoftGraph

# Get guest users with sign-in activity
$guestAccounts = Get-GuestUsersWithSignInActivity

if ($guestAccounts.Count -eq 0) {
    Write-Host "`nNo guest accounts match the specified criteria." -ForegroundColor Yellow
}
else {
    Write-Host "`nFound $($guestAccounts.Count) guest accounts matching the criteria." -ForegroundColor Green

    # Display results in console
    Write-Host "`n===============================================" -ForegroundColor Cyan
    Write-Host "  Guest Account Sign-In Summary" -ForegroundColor Cyan
    Write-Host "===============================================" -ForegroundColor Cyan

    $guestAccounts | Format-Table -Property DisplayName, UserPrincipalName, AccountEnabled, LastSuccessfulSignIn, DaysSinceLastSignIn -AutoSize

    # Export to CSV if path is specified
    if ($ExportPath) {
        try {
            $guestAccounts | Export-Csv -Path $ExportPath -NoTypeInformation -Encoding UTF8
            Write-Host "`nReport exported successfully to: $ExportPath" -ForegroundColor Green
        }
        catch {
            Write-Error "Failed to export report to CSV: $_"
        }
    }

    # Display summary statistics
    Write-Host "`n===============================================" -ForegroundColor Cyan
    Write-Host "  Statistics" -ForegroundColor Cyan
    Write-Host "===============================================" -ForegroundColor Cyan

    $enabledCount = ($guestAccounts | Where-Object { $_.AccountEnabled -eq $true }).Count
    $disabledCount = ($guestAccounts | Where-Object { $_.AccountEnabled -eq $false }).Count
    $neverSignedIn = ($guestAccounts | Where-Object { $_.LastSuccessfulSignIn -eq "Never" }).Count
    $signedInLast30Days = ($guestAccounts | Where-Object { $_.DaysSinceLastSignIn -ne "Never" -and $_.DaysSinceLastSignIn -le 30 }).Count
    $signedInLast90Days = ($guestAccounts | Where-Object { $_.DaysSinceLastSignIn -ne "Never" -and $_.DaysSinceLastSignIn -le 90 }).Count

    Write-Host "  Total Guest Accounts: $($guestAccounts.Count)" -ForegroundColor White
    Write-Host "  Enabled Accounts: $enabledCount" -ForegroundColor Green
    Write-Host "  Disabled Accounts: $disabledCount" -ForegroundColor Yellow
    Write-Host "  Never Signed In: $neverSignedIn" -ForegroundColor Red
    Write-Host "  Signed In (Last 30 days): $signedInLast30Days" -ForegroundColor Green
    Write-Host "  Signed In (Last 90 days): $signedInLast90Days" -ForegroundColor Cyan
    Write-Host ""
}

# Disconnect from Microsoft Graph
Write-Host "Disconnecting from Microsoft Graph..." -ForegroundColor Cyan
Disconnect-MgGraph | Out-Null
Write-Host "Disconnected successfully." -ForegroundColor Green
Write-Host ""
Write-Host "Script execution completed." -ForegroundColor Cyan
