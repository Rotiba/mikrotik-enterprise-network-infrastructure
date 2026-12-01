# ==================================================
# ENTERPRISE ACTIVE DIRECTORY INSTALLATION
# Heritage Worldwide Synergy Ltd
# Author: Rotiba Oluwafemi David
# Platform: Windows Server 2022
# Environment: Isolated Reference Lab
# ==================================================

#Requires -RunAsAdministrator

$ErrorActionPreference = "Stop"

$ServerName = "DC01"
$IPAddress = "192.168.20.10"
$PrefixLength = 24
$Gateway = "192.168.20.1"
$DomainName = "corp.example.test"
$NetBIOSName = "CORP"

# Select the network adapter explicitly

Get-NetAdapter

$InterfaceAlias = Read-Host "Enter the server network adapter name"

# Phase 1: Configure static IP addressing

Set-NetIPInterface `
    -InterfaceAlias $InterfaceAlias `
    -AddressFamily IPv4 `
    -Dhcp Disabled

New-NetIPAddress `
    -InterfaceAlias $InterfaceAlias `
    -IPAddress $IPAddress `
    -PrefixLength $PrefixLength `
    -DefaultGateway $Gateway

Set-DnsClientServerAddress `
    -InterfaceAlias $InterfaceAlias `
    -ServerAddresses $IPAddress

# Phase 2: Rename the server

if ($env:COMPUTERNAME -ne $ServerName) {

    Rename-Computer -NewName $ServerName

    Write-Host "Restart the server before Phase 3."

} else {

    Write-Host "Server hostname is already correct."

}

# Restart manually after completing Phase 2.
# Execute Phase 3 separately after restarting.

# Phase 3: Install Active Directory and DNS

# Install-WindowsFeature AD-Domain-Services `
#     -IncludeManagementTools

# Phase 4: Promote server to Domain Controller
# Execute separately after installing AD DS.

# Import-Module ADDSDeployment

# $DSRMPassword = Read-Host `
#     "Enter Directory Services Restore Mode password" `
#     -AsSecureString

# Install-ADDSForest `
#     -DomainName $DomainName `
#     -DomainNetbiosName $NetBIOSName `
#     -InstallDNS `
#     -SafeModeAdministratorPassword $DSRMPassword `
#     -Force

# Server will restart after successful promotion.

# END OF INSTALLATION REFERENCE
Windows Server Active Directory installation script
