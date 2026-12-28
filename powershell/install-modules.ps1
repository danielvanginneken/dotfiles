#!/usr/bin/env pwsh
# Install the PowerShell modules used for Microsoft 365 / Azure administration.
# Run with: pwsh ./powershell/install-modules.ps1 [-Profile Core|Full]
# Credentials are never stored here; sign in interactively (Connect-MgGraph etc.).
[CmdletBinding()]
param(
    [ValidateSet('Core', 'Full')]
    [string]$Profile = 'Core'
)

$ErrorActionPreference = 'Stop'

$core = @(
    'Microsoft.Graph.Authentication',
    'Microsoft.Graph.Users',
    'Microsoft.Graph.Groups',
    'Microsoft.Graph.Identity.DirectoryManagement',
    'Microsoft.Graph.DeviceManagement',
    'ExchangeOnlineManagement'
)
$full = $core + @(
    'Microsoft.Graph.Applications',
    'Microsoft.Graph.Identity.SignIns',
    'Microsoft.Graph.Reports',
    'PnP.PowerShell',
    'MicrosoftTeams',
    'Az.Accounts',
    'Az.Resources'
)

$modules = if ($Profile -eq 'Full') { $full } else { $core }

foreach ($name in $modules) {
    if (Get-Module -ListAvailable -Name $name) {
        Write-Host "ok        $name"
    } else {
        Write-Host "installing $name"
        Install-PSResource -Name $name -Scope CurrentUser -TrustRepository
    }
}
