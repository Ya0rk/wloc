<#
.SYNOPSIS
Removes the installed wloc module from a PowerShell module path.

.DESCRIPTION
Unloads the module from the current session when needed and removes the installed module directory.
By default it removes the current-user installation, but it also supports all-users or a custom root.

.PARAMETER Scope
Removal scope. Defaults to CurrentUser.

.PARAMETER DestinationRoot
Custom PowerShell module root that contains the installed wloc module directory.

.PARAMETER Help
Shows script help text.

.EXAMPLE
pwsh -File .\scripts\uninstall.ps1

.EXAMPLE
pwsh -File .\scripts\uninstall.ps1 -Scope AllUsers

.EXAMPLE
pwsh -File .\scripts\uninstall.ps1 -Root D:\Tools\PowerShell\Modules

.EXAMPLE
pwsh -File .\scripts\uninstall.ps1 -h
#>
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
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

if ([string]::IsNullOrWhiteSpace($DestinationRoot)) {
    $DestinationRoot = if ($Scope -eq 'AllUsers') {
        Join-Path -Path $env:ProgramFiles -ChildPath 'PowerShell\Modules'
    }
    else {
        Join-Path -Path $HOME -ChildPath 'Documents\PowerShell\Modules'
    }
}

$targetPath = Join-Path -Path $DestinationRoot -ChildPath 'wloc'

$loadedModule = Get-Module -Name wloc
if ($null -ne $loadedModule) {
    Remove-Module -Name wloc -Force -ErrorAction SilentlyContinue
}

if (-not (Test-Path -LiteralPath $targetPath)) {
    Write-Host "wloc is not installed at $targetPath"
    return
}

if ($PSCmdlet.ShouldProcess($targetPath, 'Remove installed wloc module')) {
    Remove-Item -LiteralPath $targetPath -Recurse -Force
    Write-Host "Removed wloc from $targetPath"
}
