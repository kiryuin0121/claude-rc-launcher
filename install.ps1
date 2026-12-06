<#
.SYNOPSIS
    Installs "Claude RC Launcher": a Windows Terminal profile + desktop shortcut for `claude remote-control`.

.DESCRIPTION
    - Copies the launcher scripts and icon to %LOCALAPPDATA%\claude-rc-launcher
    - Registers a Windows Terminal profile ("Claude Remote Control") and a color scheme ("Claude RC")
      as a JSON fragment extension. Your settings.json is NOT edited for this.
    - Creates a desktop shortcut that opens the window, or brings it to the front if it is already open.
    - If (and only if) your settings.json has "showTerminalTitleInTitlebar": false, switches it to true
      (a backup is written next to the file). The shortcut finds the window by its title.
      Skip this with -NoTitlebarPatch.

    Use -WhatIf to see what would happen without changing anything.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\install.ps1
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$InstallDir   = (Join-Path $env:LOCALAPPDATA 'claude-rc-launcher'),
    [string]$FragmentRoot = (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments'),
    [string]$ShortcutDir  = [Environment]::GetFolderPath('Desktop'),
    [switch]$NoShortcut,
    [switch]$NoTitlebarPatch
)

$ErrorActionPreference = 'Stop'

# Must match $profileGuid in src\open-claude-rc.ps1
$ProfileGuid = '{3c3e79f3-c627-4432-b31d-bca25a69fcd5}'
$ProfileName = 'Claude Remote Control'
$SchemeName  = 'Claude RC'
$AppName     = 'claude-rc-launcher'
$Root        = Split-Path -Parent $MyInvocation.MyCommand.Path

function Write-Step([string]$Message) { Write-Host "==> $Message" -ForegroundColor Cyan }

# ---------------------------------------------------------------- 1. prerequisites
Write-Step 'Checking prerequisites'
if (-not (Get-Command wt.exe -ErrorAction SilentlyContinue)) {
    throw 'Windows Terminal (wt.exe) was not found. Install it from the Microsoft Store: https://aka.ms/terminal'
}
if (Get-Command pwsh.exe -ErrorAction SilentlyContinue) {
    $Shell = 'pwsh.exe'
} else {
    $Shell = 'powershell.exe'
    Write-Warning 'PowerShell 7 (pwsh) was not found; falling back to Windows PowerShell 5.1.'
}
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Write-Warning 'Claude Code ("claude") was not found on PATH. Install it before opening the window.'
}
foreach ($f in 'src\rc-banner.ps1', 'src\open-claude-rc.ps1', 'assets\claude-rc.ico', 'assets\claude-rc.png') {
    if (-not (Test-Path (Join-Path $Root $f))) { throw "Missing file in the download: $f" }
}

# ---------------------------------------------------------------- 2. copy files
Write-Step "Copying files to $InstallDir"
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
foreach ($f in 'src\rc-banner.ps1', 'src\open-claude-rc.ps1', 'assets\claude-rc.ico', 'assets\claude-rc.png') {
    Copy-Item -Path (Join-Path $Root $f) -Destination $InstallDir -Force
}
if (-not $WhatIfPreference) {
    # Files from a downloaded ZIP carry a "downloaded from the internet" mark that blocks scripts.
    Get-ChildItem -Path $InstallDir -File | Unblock-File
}

# ---------------------------------------------------------------- 3. Windows Terminal fragment
Write-Step 'Registering the Windows Terminal profile (fragment extension)'
$bannerScript = Join-Path $InstallDir 'rc-banner.ps1'
$fragment = [ordered]@{
    profiles = @(
        [ordered]@{
            name                     = $ProfileName
            guid                     = $ProfileGuid
            commandline              = "$Shell -NoLogo -NoExit -ExecutionPolicy Bypass -File `"$bannerScript`""
            icon                     = (Join-Path $InstallDir 'claude-rc.png')
            colorScheme              = $SchemeName
            cursorShape              = 'bar'
            tabTitle                 = $ProfileName
            suppressApplicationTitle = $true
            startingDirectory        = '%USERPROFILE%'
            hidden                   = $false
        }
    )
    schemes = @(
        [ordered]@{
            name                = $SchemeName
            background          = '#120C09'
            foreground          = '#EADFD4'
            cursorColor         = '#D97757'
            selectionBackground = '#43291D'
            black               = '#1C130F'
            red                 = '#E5645B'
            green               = '#9DBF7F'
            yellow              = '#E3B65E'
            blue                = '#7FA9D8'
            purple              = '#C995BC'
            cyan                = '#74C3B8'
            white               = '#D9CFC5'
            brightBlack         = '#7A675B'
            brightRed           = '#F27D73'
            brightGreen         = '#B3D494'
            brightYellow        = '#F0CB7C'
            brightBlue          = '#9BC0E8'
            brightPurple        = '#DBADD0'
            brightCyan          = '#93D6CC'
            brightWhite         = '#FBF5EE'
        }
    )
}
$fragmentDir  = Join-Path $FragmentRoot $AppName
$fragmentFile = Join-Path $fragmentDir 'claude-rc.json'
if ($PSCmdlet.ShouldProcess($fragmentFile, 'Write Windows Terminal fragment')) {
    New-Item -ItemType Directory -Force -Path $fragmentDir | Out-Null
    $json = $fragment | ConvertTo-Json -Depth 6
    [System.IO.File]::WriteAllText($fragmentFile, $json, (New-Object System.Text.UTF8Encoding($false)))
}

# ---------------------------------------------------------------- 4. desktop shortcut
if (-not $NoShortcut) {
    Write-Step 'Creating the desktop shortcut'
    $lnkPath = Join-Path $ShortcutDir "$ProfileName.lnk"
    if ($PSCmdlet.ShouldProcess($lnkPath, 'Create shortcut')) {
        $wsh = New-Object -ComObject WScript.Shell
        $lnk = $wsh.CreateShortcut($lnkPath)
        $lnk.TargetPath   = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $lnk.Arguments    = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$(Join-Path $InstallDir 'open-claude-rc.ps1')`""
        $lnk.IconLocation = (Join-Path $InstallDir 'claude-rc.ico') + ',0'
        $lnk.WindowStyle  = 7
        $lnk.Description  = 'Open Claude Remote Control (or bring it to the front)'
        $lnk.Save()
    }
}

# ---------------------------------------------------------------- 5. window-title setting
if (-not $NoTitlebarPatch) {
    Write-Step 'Checking the Windows Terminal title setting'
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'),
        (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json'),
        (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json')
    )
    foreach ($settings in $candidates) {
        if (-not (Test-Path $settings)) { continue }
        $text = [System.IO.File]::ReadAllText($settings)
        if ($text -notmatch '"showTerminalTitleInTitlebar"\s*:\s*false') { continue }
        if ($PSCmdlet.ShouldProcess($settings, 'Set "showTerminalTitleInTitlebar" to true (backup is kept)')) {
            Copy-Item -Path $settings -Destination "$settings.claude-rc-backup" -Force
            $patched = [regex]::Replace($text, '("showTerminalTitleInTitlebar"\s*:\s*)false', '${1}true')
            [System.IO.File]::WriteAllText($settings, $patched, (New-Object System.Text.UTF8Encoding($false)))
            Write-Host "    patched: $settings (backup: $settings.claude-rc-backup)"
        }
    }
}

Write-Host ''
Write-Host 'Done.' -ForegroundColor Green
Write-Host "  - Open Windows Terminal and pick '$ProfileName' from the new-tab menu (restart Windows Terminal if it is not listed)."
if (-not $NoShortcut) {
    Write-Host "  - Or use the desktop shortcut '$ProfileName'. Right-click it > Show more options > Pin to taskbar."
}
