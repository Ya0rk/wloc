# wloc

`wloc` is a PowerShell CLI for Windows that scans a project directory and reports:

- file count
- blank lines
- comment lines
- code lines
- a terminal bar chart of code volume by language

It is designed as a small PowerShell module so it can be installed from a GitHub repository and used directly in Windows Terminal.

## Features

- Recursive project scan with sensible default excludes
- Language-aware comment detection for common languages
- Terminal-friendly summary table and code-volume chart
- Structured object output for automation
- JSON output for CI or editor integration

## Project Layout

```text
src/wloc/
  Public/      # exported commands
  Private/     # internal helpers
  wloc.psd1    # module manifest
  wloc.psm1    # module entrypoint
scripts/
  install.ps1  # install module from repo clone
  uninstall.ps1 # uninstall module cleanly
  package.ps1  # build release zip
tests/
  Wloc.Tests.ps1
```

## Install From GitHub

### Option 1: clone and install

```powershell
git clone git@github.com:Ya0rk/wloc.git
Set-Location .\wloc
pwsh -File .\scripts\install.ps1
```

After installation:

```powershell
wloc .
```

Show install help:

```powershell
pwsh -File .\scripts\install.ps1 -h
```

Default install scope is `CurrentUser`, which installs the module to:

```text
$HOME\Documents\PowerShell\Modules\
```

Install for all users:

```powershell
pwsh -File .\scripts\install.ps1 -Scope AllUsers
```

Install to a custom module root:

```powershell
pwsh -File .\scripts\install.ps1 -Root D:\Tools\PowerShell\Modules
```

### Uninstall

```powershell
pwsh -File .\scripts\uninstall.ps1
```

For an all-users install:

```powershell
pwsh -File .\scripts\uninstall.ps1 -Scope AllUsers
```

Uninstall from a custom module root:

```powershell
pwsh -File .\scripts\uninstall.ps1 -Root D:\Tools\PowerShell\Modules
```

Show uninstall help:

```powershell
pwsh -File .\scripts\uninstall.ps1 -h
```

### Option 2: install from a GitHub release zip

1. Download the latest `wloc.zip` from the repository Releases page.
2. Extract it.
3. Copy the `wloc` folder into:

```text
$HOME\Documents\PowerShell\Modules\
```

## Usage

### Scan the current project

```powershell
wloc .
```

### Show help

```powershell
wloc -h
```

### Limit the chart to top 5 languages

```powershell
wloc . -Top 5
```

### Skip chart output

```powershell
wloc . -NoChart
```

### Emit JSON

```powershell
wloc . -Json
```

### Get the raw report object

```powershell
Get-WlocReport -Path .
```

## Default Excludes

The scanner skips common generated or dependency folders such as:

- `.git`
- `node_modules`
- `bin`
- `obj`
- `dist`
- `build`
- `coverage`
- `.next`
- `.nuxt`
- `.venv`
- `venv`

Use `-Exclude` to add custom wildcard patterns.

## Release Packaging

Build a release zip locally:

```powershell
pwsh -File .\scripts\package.ps1
```

Show packaging help:

```powershell
pwsh -File .\scripts\package.ps1 -h
```

The GitHub workflow in `.github/workflows/release.yml` packages the module automatically when you push a tag like `v0.1.0`.

## Commands

- `Invoke-Wloc`
- `Get-WlocReport`
- alias: `wloc`

## Requirements

- PowerShell 7.2+
- Windows

## Example

```text
WLOC report for D:\Code\MyProject
Scanned at: 2026-05-14 18:00:00 +08:00

Totals

Files Blank Comment Code Total
----- ----- ------- ---- -----
   42   319     146 2510  2975

By language

Language    Files Blank Comment Code Total
--------    ----- ----- ------- ---- -----
PowerShell     18   144      88 1102  1334
TypeScript     10    97      21  884  1002
Markdown        4    35       0  163   198

Code volume

PowerShell | ████████████████████████████████████████ 1102
TypeScript | ████████████████████████████████ 884
Markdown   | ██████ 163
```
