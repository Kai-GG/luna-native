# End-to-end check that the Win32 window stays live while async I/O runs.
# The async sample (cmd/async_io_windows) runs a timer, a file round trip and
# a loopback HTTP request next to the window. With --selftest-click it only
# quits once all of that arrived AND the button was clicked, so passing proves
# that a BM_CLICK message was handled while the async tasks were running, and
# that async results (woken from other threads through the message-only wake
# window) reached the UI. Needs an interactive desktop session.
param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaAsync {
  public delegate bool EnumProc(IntPtr h, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr state);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindow(string cls, string title);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  public static IntPtr FindButton(IntPtr window, string text) {
    IntPtr found = IntPtr.Zero;
    EnumChildWindows(window, (h, s) => {
      var c = new StringBuilder(64); GetClassName(h, c, c.Capacity);
      var t = new StringBuilder(256); GetWindowText(h, t, t.Capacity);
      if (c.ToString() == "Button" && t.ToString().Contains(text)) { found = h; return false; }
      return true;
    }, IntPtr.Zero);
    return found;
  }
}
'@
$out = [System.IO.Path]::GetTempFileName()
$err = [System.IO.Path]::GetTempFileName()
$proc = Start-Process -FilePath $Executable -ArgumentList '--selftest-click' -PassThru -RedirectStandardOutput $out -RedirectStandardError $err
try {
  $deadline = (Get-Date).AddSeconds(60)
  $windowSeen = $false
  while (-not $proc.HasExited) {
    if ((Get-Date) -gt $deadline) { throw 'the app did not finish in 60 s' }
    $window = [LunaAsync]::FindWindow('LunaNativePrototype', 'Luna Native')
    if ($window -ne [IntPtr]::Zero) {
      if (-not $windowSeen) { Write-Host 'ok: window is up while async tasks run'; $windowSeen = $true }
      $button = [LunaAsync]::FindButton($window, 'Click me')
      if ($button -ne [IntPtr]::Zero) { [void][LunaAsync]::PostMessage($button, 0x00F5, [IntPtr]::Zero, [IntPtr]::Zero) } # BM_CLICK
    }
    Start-Sleep -Milliseconds 300
  }
  $proc.WaitForExit()
  $text = (Get-Content -Raw $out) + (Get-Content -Raw $err)
  Write-Host $text
  if ($proc.ExitCode -ne 0) { throw "exit status $($proc.ExitCode)" }
  if ($text -notmatch 'luna-async: selftest passed') { throw 'selftest did not pass' }
  if ($text -notmatch 'clicks=[1-9]') { throw 'no click was handled' }
  if (-not $windowSeen) { throw 'the window was never seen' }
  Write-Host 'ok: timer, file and HTTP results reached the UI and a click was handled meanwhile'
} finally {
  if (-not $proc.HasExited) { $proc.Kill() }
  Remove-Item -Force -ErrorAction SilentlyContinue $out, $err
}
