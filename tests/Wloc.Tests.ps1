$moduleManifest = Join-Path -Path $PSScriptRoot -ChildPath '..\src\wloc\wloc.psd1'
Import-Module $moduleManifest -Force

function Assert-Equal {
    param(
        $Actual,
        $Expected,
        [string]$Label
    )

    if ($Actual -ne $Expected) {
        throw "$Label expected '$Expected' but got '$Actual'."
    }
}

function Assert-NotMatch {
    param(
        [string]$Actual,
        [string]$Pattern,
        [string]$Label
    )

    if ($Actual -match $Pattern) {
        throw "$Label unexpectedly matched pattern '$Pattern'."
    }
}

Describe 'Get-WlocReport' {
    It 'counts files, blanks, comments, and code for the sample project' {
        $samplePath = Join-Path -Path $PSScriptRoot -ChildPath 'fixtures\sample-app'
        $report = Get-WlocReport -Path $samplePath

        Assert-Equal -Actual $report.Totals.Files -Expected 3 -Label 'Totals.Files'
        Assert-Equal -Actual $report.Totals.Blank -Expected 3 -Label 'Totals.Blank'
        Assert-Equal -Actual $report.Totals.Comment -Expected 7 -Label 'Totals.Comment'
        Assert-Equal -Actual $report.Totals.Code -Expected 6 -Label 'Totals.Code'
        Assert-Equal -Actual $report.Totals.Total -Expected 16 -Label 'Totals.Total'
    }

    It 'skips default generated directories and binary assets' {
        $samplePath = Join-Path -Path $PSScriptRoot -ChildPath 'fixtures\sample-app'
        $report = Get-WlocReport -Path $samplePath

        Assert-NotMatch -Actual ($report.Files.RelativePath -join "`n") -Pattern ([regex]::Escape('assets\logo.png')) -Label 'Scanned file list'
        Assert-NotMatch -Actual ($report.Languages.Language -join "`n") -Pattern 'PNG' -Label 'Language summary'
    }

    It 'supports custom exclude patterns' {
        $samplePath = Join-Path -Path $PSScriptRoot -ChildPath 'fixtures\sample-app'
        $report = Get-WlocReport -Path $samplePath -Exclude 'docs\*'

        Assert-Equal -Actual $report.Totals.Files -Expected 2 -Label 'Excluded Totals.Files'
        Assert-Equal -Actual $report.Totals.Blank -Expected 2 -Label 'Excluded Totals.Blank'
        Assert-Equal -Actual $report.Totals.Comment -Expected 7 -Label 'Excluded Totals.Comment'
        Assert-Equal -Actual $report.Totals.Code -Expected 4 -Label 'Excluded Totals.Code'
        Assert-Equal -Actual $report.Totals.Total -Expected 13 -Label 'Excluded Totals.Total'
    }
}
