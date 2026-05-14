$moduleManifest = Join-Path -Path $PSScriptRoot -ChildPath '..\src\wloc\wloc.psd1'
Import-Module $moduleManifest -Force

Describe 'Get-WlocReport' {
    It 'counts files, blanks, comments, and code for the sample project' {
        $samplePath = Join-Path -Path $PSScriptRoot -ChildPath 'fixtures\sample-app'
        $report = Get-WlocReport -Path $samplePath

        if ($report.Totals.Files -ne 3) { throw "Totals.Files expected '3' but got '$($report.Totals.Files)'." }
        if ($report.Totals.Blank -ne 3) { throw "Totals.Blank expected '3' but got '$($report.Totals.Blank)'." }
        if ($report.Totals.Comment -ne 7) { throw "Totals.Comment expected '7' but got '$($report.Totals.Comment)'." }
        if ($report.Totals.Code -ne 6) { throw "Totals.Code expected '6' but got '$($report.Totals.Code)'." }
        if ($report.Totals.Total -ne 16) { throw "Totals.Total expected '16' but got '$($report.Totals.Total)'." }
    }

    It 'skips default generated directories and binary assets' {
        $samplePath = Join-Path -Path $PSScriptRoot -ChildPath 'fixtures\sample-app'
        $report = Get-WlocReport -Path $samplePath

        $relativePaths = $report.Files.RelativePath -join "`n"
        $languages = $report.Languages.Language -join "`n"

        if ($relativePaths -match [regex]::Escape('assets\logo.png')) {
            throw "Scanned file list unexpectedly included assets\\logo.png."
        }

        if ($languages -match 'PNG') {
            throw "Language summary unexpectedly included PNG."
        }
    }

    It 'supports custom exclude patterns' {
        $samplePath = Join-Path -Path $PSScriptRoot -ChildPath 'fixtures\sample-app'
        $report = Get-WlocReport -Path $samplePath -Exclude 'docs\*'

        if ($report.Totals.Files -ne 2) { throw "Excluded Totals.Files expected '2' but got '$($report.Totals.Files)'." }
        if ($report.Totals.Blank -ne 2) { throw "Excluded Totals.Blank expected '2' but got '$($report.Totals.Blank)'." }
        if ($report.Totals.Comment -ne 7) { throw "Excluded Totals.Comment expected '7' but got '$($report.Totals.Comment)'." }
        if ($report.Totals.Code -ne 4) { throw "Excluded Totals.Code expected '4' but got '$($report.Totals.Code)'." }
        if ($report.Totals.Total -ne 13) { throw "Excluded Totals.Total expected '13' but got '$($report.Totals.Total)'." }
    }
}
