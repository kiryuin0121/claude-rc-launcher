# Open the "Claude Remote Control" Windows Terminal window.
# - If a window titled "Claude Remote Control" exists: restore it (if minimized) and bring it to the front.
# - Else, if a `claude remote-control` server is already running (for example as a background tab of another
#   Windows Terminal window): bring that terminal's windows to the front instead of starting a second server.
# - Else: open a new window with the profile.
# NOTE: keep this file ASCII-only. Windows PowerShell 5.1 misreads UTF-8 without BOM.
$title = 'Claude Remote Control'
$profileGuid = '{3c3e79f3-c627-4432-b31d-bca25a69fcd5}'   # must match install.ps1

Add-Type @'
using System;
using System.Collections.Generic;
using System.Text;
using System.Runtime.InteropServices;
public class RcWin {
    public delegate bool EnumProc(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc p, IntPtr l);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int c);
    [DllImport("user32.dll")] static extern bool BringWindowToTop(IntPtr h);
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] static extern bool AttachThreadInput(uint a, uint b, bool attach);
    [DllImport("kernel32.dll")] static extern uint GetCurrentThreadId();
    [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);

    static bool IsTerminalWindow(IntPtr h) {
        var cls = new StringBuilder(256);
        GetClassName(h, cls, 256);
        return cls.ToString() == "CASCADIA_HOSTING_WINDOW_CLASS";
    }

    // Find the real Windows Terminal top-level window (matched by class name) with this title.
    // Other windows can share the title, so the class check is required.
    public static IntPtr Find(string title) {
        IntPtr found = IntPtr.Zero;
        EnumWindows((h, l) => {
            if (!IsTerminalWindow(h)) return true;
            var sb = new StringBuilder(256);
            GetWindowText(h, sb, 256);
            if (sb.ToString() == title) { found = h; return false; }
            return true;
        }, IntPtr.Zero);
        return found;
    }

    // All Windows Terminal windows owned by the given WindowsTerminal.exe process.
    public static List<IntPtr> FindByPid(uint pid) {
        var list = new List<IntPtr>();
        EnumWindows((h, l) => {
            if (!IsTerminalWindow(h)) return true;
            uint owner;
            GetWindowThreadProcessId(h, out owner);
            if (owner == pid) list.Add(h);
            return true;
        }, IntPtr.Zero);
        return list;
    }

    public static void Activate(IntPtr h) {
        if (IsIconic(h)) ShowWindow(h, 9);   // SW_RESTORE
        // Work around the foreground lock: tap Alt, attach input threads, then switch.
        keybd_event(0x12, 0, 0, UIntPtr.Zero);
        keybd_event(0x12, 0, 2, UIntPtr.Zero);
        uint pid;
        uint fgThread = GetWindowThreadProcessId(GetForegroundWindow(), out pid);
        uint me = GetCurrentThreadId();
        bool attached = fgThread != me && AttachThreadInput(me, fgThread, true);
        BringWindowToTop(h);
        SetForegroundWindow(h);
        if (attached) AttachThreadInput(me, fgThread, false);
    }
}
'@

# A running `claude remote-control` server (not the Claude desktop app's helper processes).
function Get-RcServer {
    Get-CimInstance Win32_Process -Filter "Name='claude.exe'" |
        Where-Object { $_.CommandLine -match '\sremote-control(\s|$)' -and $_.CommandLine -notmatch '--type=' } |
        Select-Object -First 1
}

# PID of the WindowsTerminal.exe process that hosts the given process, or $null.
function Get-TerminalPid($proc) {
    $all = Get-CimInstance Win32_Process
    $cur = $proc
    for ($i = 0; $i -lt 12 -and $cur; $i++) {
        $parentId = $cur.ParentProcessId
        $cur = $all | Where-Object { $_.ProcessId -eq $parentId } | Select-Object -First 1
        if ($cur -and $cur.Name -eq 'WindowsTerminal.exe') { return [uint32]$cur.ProcessId }
    }
    return $null
}

# 1) a window titled "Claude Remote Control"
$h = [RcWin]::Find($title)
if ($h -ne [IntPtr]::Zero) {
    [RcWin]::Activate($h)
    return
}

# 2) the server is already running somewhere (e.g. a background tab): do not start a second one
$server = Get-RcServer
if ($server) {
    $wtPid = Get-TerminalPid $server
    if ($wtPid) {
        $wins = [RcWin]::FindByPid($wtPid)
        if ($wins.Count -gt 0) {
            foreach ($w in $wins) { [RcWin]::Activate($w) }
            return
        }
    }
}

# 3) nothing running: open a new window.
# Pass the profile by GUID: a name with spaces gets split into separate arguments.
Start-Process wt.exe -ArgumentList '-w', 'new', '-p', $profileGuid
