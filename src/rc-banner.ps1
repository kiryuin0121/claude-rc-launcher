param(
    [switch]$BannerOnly,            # draw the banner only (for testing)
    [string[]]$ClaudeArgs = @()     # extra arguments passed to `claude remote-control`
)

# Claude Remote Control launcher: Clawd + big title (ANSI Shadow block font), then start remote control.
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$e = [char]27
$orange = "$e[38;2;217;119;87m"    # Claude orange (#D97757)
$shadow = "$e[38;2;122;66;47m"     # darker orange for the shadow strokes
$reset  = "$e[0m"

$clawd = @(
    '  ▐▛███▜▌',
    ' ▝▜█████▛▘',
    '   ▘▘ ▝▝'
)

$title = @'
 ██████╗██╗      █████╗ ██╗   ██╗██████╗ ███████╗    ██████╗  ██████╗
██╔════╝██║     ██╔══██╗██║   ██║██╔══██╗██╔════╝    ██╔══██╗██╔════╝
██║     ██║     ███████║██║   ██║██║  ██║█████╗      ██████╔╝██║
██║     ██║     ██╔══██║██║   ██║██║  ██║██╔══╝      ██╔══██╗██║
╚██████╗███████╗██║  ██║╚██████╔╝██████╔╝███████╗    ██║  ██║╚██████╗
 ╚═════╝╚══════╝╚═╝  ╚═╝ ╚═════╝ ╚═════╝ ╚══════╝    ╚═╝  ╚═╝ ╚═════╝
'@

function Format-Block([string]$s) {
    # fill = orange, box-drawing shadow = darker orange
    # NOTE: '$1' must stay literal here (it is the regex capture group, not a variable)
    $s = $s -replace '(█+)', ($orange + '$1' + $reset)
    $s = $s -replace '([╔╗╚╝═║]+)', ($shadow + '$1' + $reset)
    $s
}

try { Clear-Host } catch { }
Write-Host ''
foreach ($l in $clawd) { Write-Host "$orange$l$reset" }
Write-Host ''
foreach ($l in ($title -split "`r?`n")) { Write-Host (Format-Block $l) }
Write-Host ''
$bold = "$e[1m"
Write-Host "  ${orange}${bold}✻ Control Claude Code on this PC from your phone or browser${reset}"
Write-Host ''

if (-not $BannerOnly) {
    if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
        Write-Host "  'claude' was not found on PATH. Install Claude Code first: https://code.claude.com/docs" -ForegroundColor Yellow
        return
    }

    # Remote Control allows only one server per folder. If one is already running (for example in a
    # background tab), explain that instead of failing with a cryptic error, then close this tab.
    $running = Get-CimInstance Win32_Process -Filter "Name='claude.exe'" |
        Where-Object { $_.CommandLine -match '\sremote-control(\s|$)' -and $_.CommandLine -notmatch '--type=' } |
        Select-Object -First 1
    if ($running) {
        Write-Host "  Claude Remote Control is already running on this PC (PID $($running.ProcessId))." -ForegroundColor Yellow
        Write-Host '  Use that window or tab. To restart it, press Ctrl+C there first.' -ForegroundColor Yellow
        Write-Host '  This tab will close in 10 seconds.' -ForegroundColor DarkGray
        Start-Sleep -Seconds 10
        exit
    }

    claude remote-control @ClaudeArgs
}