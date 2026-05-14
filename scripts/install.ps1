<#
.SYNOPSIS
Installs the wloc module into a PowerShell module path.

.DESCRIPTION
Copies the module from the repository source directory into a PowerShell module root.
By default it installs for the current user, but it also supports all-users or a custom root.

.PARAMETER Scope
Installation scope. Defaults to CurrentUser.

.PARAMETER DestinationRoot
Custom PowerShell module root. The module is installed into a wloc subdirectory under this root.

.PARAMETER Help
Shows script help text.

.EXAMPLE
pwsh -File .\scripts\install.ps1

.EXAMPLE
pwsh -File .\scripts\install.ps1 -Scope AllUsers

.EXAMPLE
pwsh -File .\scripts\install.ps1 -Root D:\Tools\PowerShell\Modules

.EXAMPLE
pwsh -File .\scripts\install.ps1 -h
#>
[CmdletBinding()]
param(
    [Alias('h')]
    [switch]$Help,

    [ValidateSet('CurrentUser', 'AllUsers')]
    [string]$Scope = 'CurrentUser',

    [Alias('Root')]
    [string]$DestinationRoot
)

if ($Help) {
    Get-Help $PSCommandPath -Detailed | Out-Host
    return
}

$repoRoot = Split-Path -Path $PSScriptRoot -Parent
$moduleSource = Join-Path -Path $repoRoot -ChildPath 'src\wloc'

if (-not (Test-Path -LiteralPath $moduleSource)) {
    throw "Module source not found at '$moduleSource'."
}

if ([string]::IsNullOrWhiteSpace($DestinationRoot)) {
    $DestinationRoot = if ($Scope -eq 'AllUsers') {
        Join-Path -Path $env:ProgramFiles -ChildPath 'PowerShell\Modules'
    }
    else {
        Join-Path -Path $HOME -ChildPath 'Documents\PowerShell\Modules'
    }
}

$targetPath = Join-Path -Path $DestinationRoot -ChildPath 'wloc'

New-Item -ItemType Directory -Path $DestinationRoot -Force | Out-Null

if (Test-Path -LiteralPath $targetPath) {
    Remove-Item -LiteralPath $targetPath -Recurse -Force
}

Copy-Item -LiteralPath $moduleSource -Destination $targetPath -Recurse -Force

Write-Host "Installed wloc to $targetPath"
Write-Host "Start a new PowerShell session or run: Import-Module wloc -Force"
