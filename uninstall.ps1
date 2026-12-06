<#
.SYNOPSIS
    Removes everything install.ps1 created.

.DESCRIPTION
    Deletes the Windows Terminal fragment (profile + color scheme), the install folder and the desktop shortcut.
    It does not touch your settings.json. If install.ps1 changed "showTerminalTitleInTitlebar", the backup file
    is left next to settings.json so you can restore it if you want.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$InstallDir   = (Join-Path $env:LOCALAPPDATA 'claude-rc-launcher'),
    [string]$FragmentRoot = (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\Fragments'),
    [string]$ShortcutDir  = [Environment]::GetFolderPath('Desktop')
)

$ErrorActionPreference = 'Stop'
$AppName = 'claude-rc-launcher'

function Remove-IfExists([string]$Path) {
    if (Test-Path $Path) {
        if ($PSCmdlet.ShouldProcess($Path, 'Remove')) {
            Remove-Item -Path $Path -Recurse -Force
            Write-Host "removed: $Path"
        }
    } else {
        Write-Host "not found (skipped): $Path"
    }
}

Remove-IfExists (Join-Path $FragmentRoot $AppName)
Remove-IfExists (Join-Path $ShortcutDir 'Claude Remote Control.lnk')
Remove-IfExists $InstallDir

$backups = @(
    (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json.claude-rc-backup'),
    (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json.claude-rc-backup'),
    (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json.claude-rc-backup')
) | Where-Object { Test-Path $_ }
foreach ($b in $backups) {
    Write-Host "note: a settings backup made by install.ps1 exists: $b" -ForegroundColor Yellow
}

Write-Host 'Done. If you pinned the shortcut to the taskbar, unpin it manually.' -ForegroundColor Green
