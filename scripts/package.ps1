<#
.SYNOPSIS
Builds a zip archive for GitHub release distribution.

.DESCRIPTION
Collects the module, README, and license into a staging directory and produces a versioned zip file.

.PARAMETER OutputDirectory
Output directory for the staging folder and release archive.

.PARAMETER Help
Shows script help text.

.EXAMPLE
pwsh -File .\scripts\package.ps1

.EXAMPLE
pwsh -File .\scripts\package.ps1 -OutputDirectory artifacts

.EXAMPLE
pwsh -File .\scripts\package.ps1 -h
#>
[CmdletBinding()]
param(
    [Alias('h')]
    [switch]$Help,

    [string]$OutputDirectory = 'dist'
)

if ($Help) {
    Get-Help $PSCommandPath -Detailed | Out-Host
    return
}

$repoRoot = Split-Path -Path $PSScriptRoot -Parent
$moduleManifestPath = Join-Path -Path $repoRoot -ChildPath 'src\wloc\wloc.psd1'

if (-not (Test-Path -LiteralPath $moduleManifestPath)) {
    throw "Module manifest not found at '$moduleManifestPath'."
}

$manifest = Import-PowerShellDataFile -Path $moduleManifestPath
$version = $manifest.ModuleVersion

$outputRoot = Join-Path -Path $repoRoot -ChildPath $OutputDirectory
$stagingRoot = Join-Path -Path $outputRoot -ChildPath 'wloc'
$zipPath = Join-Path -Path $outputRoot -ChildPath "wloc-$version.zip"

if (Test-Path -LiteralPath $stagingRoot) {
    Remove-Item -LiteralPath $stagingRoot -Recurse -Force
}

if (Test-Path -LiteralPath $zipPath) {
    Remove-Item -LiteralPath $zipPath -Force
}

New-Item -ItemType Directory -Path $stagingRoot -Force | Out-Null

Copy-Item -LiteralPath (Join-Path -Path $repoRoot -ChildPath 'src\wloc') -Destination (Join-Path -Path $stagingRoot -ChildPath 'wloc') -Recurse -Force
Copy-Item -LiteralPath (Join-Path -Path $repoRoot -ChildPath 'README.md') -Destination (Join-Path -Path $stagingRoot -ChildPath 'README.md') -Force
Copy-Item -LiteralPath (Join-Path -Path $repoRoot -ChildPath 'LICENSE') -Destination (Join-Path -Path $stagingRoot -ChildPath 'LICENSE') -Force

Compress-Archive -Path (Join-Path -Path $stagingRoot -ChildPath '*') -DestinationPath $zipPath -Force

Write-Host "Created $zipPath"
