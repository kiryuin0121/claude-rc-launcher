# Open the "Claude Remote Control" Windows Terminal window.
# If it is already open: restore it (if minimized) and bring it to the front.
# NOTE: keep this file ASCII-only. Windows PowerShell 5.1 misreads UTF-8 without BOM.
$title = 'Claude Remote Control'
$profileGuid = '{3c3e79f3-c627-4432-b31d-bca25a69fcd5}'   # must match install.ps1

Add-Type @'
using System;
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

    // Find the real Windows Terminal top-level window (matched by class name) with this title.
    // Other windows can share the title, so the class check is required.
    public static IntPtr Find(string title) {
        IntPtr found = IntPtr.Zero;
        EnumWindows((h, l) => {
            var cls = new StringBuilder(256);
            GetClassName(h, cls, 256);
            if (cls.ToString() != "CASCADIA_HOSTING_WINDOW_CLASS") return true;
            var sb = new StringBuilder(256);
            GetWindowText(h, sb, 256);
            if (sb.ToString() == title) { found = h; return false; }
            return true;
        }, IntPtr.Zero);
        return found;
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

$h = [RcWin]::Find($title)
if ($h -ne [IntPtr]::Zero) {
    [RcWin]::Activate($h)
} else {
    # Pass the profile by GUID: a name with spaces gets split into separate arguments.
    Start-Process wt.exe -ArgumentList '-w', 'new', '-p', $profileGuid
}
