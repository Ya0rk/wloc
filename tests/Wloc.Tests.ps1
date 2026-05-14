$moduleManifest = Join-Path -Path $PSScriptRoot -ChildPath '..\src\wloc\wloc.psd1'
Import-Module $moduleManifest -Force

Describe 'Get-WlocReport' {
    It 'counts files, blanks, comments, and code for the sample project' {
        $samplePath = Join-Path -Path $PSScriptRoot -ChildPath 'fixtures\sample-app'
        $report = Get-WlocReport -Path $samplePath

        $report.Totals.Files | Should Be 3
        $report.Totals.Blank | Should Be 3
        $report.Totals.Comment | Should Be 7
        $report.Totals.Code | Should Be 6
        $report.Totals.Total | Should Be 16
    }

    It 'skips default generated directories and binary assets' {
        $samplePath = Join-Path -Path $PSScriptRoot -ChildPath 'fixtures\sample-app'
        $report = Get-WlocReport -Path $samplePath

        ($report.Files.RelativePath -join "`n") | Should Not Match ([regex]::Escape('assets\logo.png'))
        ($report.Languages.Language -join "`n") | Should Not Match 'PNG'
    }

    It 'supports custom exclude patterns' {
        $samplePath = Join-Path -Path $PSScriptRoot -ChildPath 'fixtures\sample-app'
        $report = Get-WlocReport -Path $samplePath -Exclude 'docs\*'

        $report.Totals.Files | Should Be 2
        $report.Totals.Blank | Should Be 2
        $report.Totals.Comment | Should Be 7
        $report.Totals.Code | Should Be 4
        $report.Totals.Total | Should Be 13
    }
}
