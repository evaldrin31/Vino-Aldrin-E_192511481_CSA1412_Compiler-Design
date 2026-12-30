# saves a picture of the lab window (works also if another window is in front)
param($name)
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System; using System.Text; using System.Runtime.InteropServices;
public class Win {
    public delegate bool CB(IntPtr h, IntPtr l);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern bool EnumWindows(CB c, IntPtr l);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
    [DllImport("dwmapi.dll")] public static extern int DwmGetWindowAttribute(IntPtr h, int a, out RECT r, int s);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
    public static IntPtr Find(string t) { IntPtr f = IntPtr.Zero; EnumWindows((h, l) => { var s = new StringBuilder(300); GetWindowText(h, s, 300); if (IsWindowVisible(h) && s.ToString().Contains(t)) { f = h; return false; } return true; }, IntPtr.Zero); return f; }
}
'@
[void][Win]::SetProcessDPIAware()
Start-Sleep -Milliseconds 1500
$h = [Win]::Find('CSA1412 Assignment 1 Part 2')
if ($h -eq [IntPtr]::Zero) { 'window not found' ; exit 1 }
$r = New-Object Win+RECT; [void][Win]::GetWindowRect($h, [ref]$r)
$m = New-Object System.Drawing.Bitmap ($r.R - $r.L), ($r.B - $r.T)
$g = [System.Drawing.Graphics]::FromImage($m); $dc = $g.GetHdc()
[void][Win]::PrintWindow($h, $dc, 2)
$g.ReleaseHdc($dc); $m.Save("$PSScriptRoot\screenshots\$name.png"); $g.Dispose(); $m.Dispose()
