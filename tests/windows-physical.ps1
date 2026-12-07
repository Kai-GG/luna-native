# Drives the sample app with OS-level input injected by SendInput (a real
# mouse click on the button and Unicode keystrokes into the edit control)
# instead of window messages. It needs an interactive desktop session in which
# the app's window can become the foreground window. This is synthetic input
# from a process, not a person typing, and it does not exercise an IME.
param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaInput {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int Left,Top,Right,Bottom; }
  [StructLayout(LayoutKind.Sequential)] public struct MOUSEINPUT { public int dx,dy; public uint mouseData,dwFlags,time; public IntPtr extra; }
  [StructLayout(LayoutKind.Sequential)] public struct KEYBDINPUT { public ushort wVk,wScan; public uint dwFlags,time; public IntPtr extra; }
  [StructLayout(LayoutKind.Explicit)] public struct U { [FieldOffset(0)] public MOUSEINPUT mi; [FieldOffset(0)] public KEYBDINPUT ki; }
  [StructLayout(LayoutKind.Sequential)] public struct INPUT { public uint type; public U u; }
  public delegate bool EnumProc(IntPtr h, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr state);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, INPUT[] inputs, int size);
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h,b,b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
  static uint Send(INPUT i) { return SendInput(1, new INPUT[] { i }, Marshal.SizeOf(typeof(INPUT))); }
  public static bool Click(IntPtr control) {
    Rect r; if (!GetWindowRect(control, out r)) return false;
    if (!SetCursorPos((r.Left + r.Right) / 2, (r.Top + r.Bottom) / 2)) return false;
    var d = new INPUT { type = 0 }; d.u.mi.dwFlags = 0x0002;
    var u = new INPUT { type = 0 }; u.u.mi.dwFlags = 0x0004;
    return Send(d) == 1 && Send(u) == 1;
  }
  public static bool TypeText(string text) {
    foreach (char c in text) {
      var d = new INPUT { type = 1 }; d.u.ki.wScan = c; d.u.ki.dwFlags = 0x0004;
      var u = new INPUT { type = 1 }; u.u.ki.wScan = c; u.u.ki.dwFlags = 0x0004 | 0x0002;
      if (Send(d) != 1 || Send(u) != 1) return false;
      System.Threading.Thread.Sleep(30);
    }
    return true;
  }
}
'@
$log = Join-Path ([IO.Path]::GetTempPath()) ("luna-phys-" + [guid]::NewGuid().ToString('N') + '.log')
$err = "$log.err"
function Log-Text {
  try {
    $fs = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite')
    try { (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Dispose() }
  } catch { '' }
}
function Wait-Condition([scriptblock]$Condition, [string]$Failure) {
  $until = [DateTime]::UtcNow.AddSeconds(10)
  do { if (& $Condition) { return }; Start-Sleep -Milliseconds 50 } while ([DateTime]::UtcNow -lt $until)
  Write-Output '--- trace ---'; Write-Output (Log-Text)
  throw $Failure
}
$proc = Start-Process -FilePath $Executable -ArgumentList '--trace' -PassThru -RedirectStandardOutput $log -RedirectStandardError $err
try {
  $deadline = [DateTime]::UtcNow.AddSeconds(20)
  do {
    Start-Sleep -Milliseconds 100; $proc.Refresh()
    if ($proc.HasExited) { throw "Application exited: $($proc.ExitCode)" }
    $window = $proc.MainWindowHandle
  } while ($window -eq [IntPtr]::Zero -and [DateTime]::UtcNow -lt $deadline)
  if ($window -eq [IntPtr]::Zero) { throw 'No window in this desktop session' }
  # The window exists before the first batch is applied: wait for the last frame.
  Wait-Condition { (Log-Text).Contains('luna: frame id=5 ') } 'The first mount did not complete'
  $children = [System.Collections.Generic.List[IntPtr]]::new()
  $cb = [LunaInput+EnumProc]{ param($h,$state) $children.Add($h); return $true }
  [void][LunaInput]::EnumChildWindows($window,$cb,[IntPtr]::Zero)
  $inc = $children | Where-Object { [LunaInput]::ClassName($_) -eq 'Button' -and [LunaInput]::Text($_) -eq 'Increment' } | Select-Object -First 1
  $edit = $children | Where-Object { [LunaInput]::ClassName($_) -eq 'Edit' } | Select-Object -First 1
  $count = $children | Where-Object { [LunaInput]::ClassName($_) -eq 'Static' -and [LunaInput]::Text($_).StartsWith('Count:') } | Select-Object -First 1
  $greeting = $children | Where-Object { [LunaInput]::ClassName($_) -eq 'Static' -and -not [LunaInput]::Text($_).StartsWith('Count:') } | Select-Object -First 1
  if (!$inc -or !$edit -or !$count -or !$greeting) { throw 'Controls not found' }
  [void][LunaInput]::SetForegroundWindow($window)
  Start-Sleep -Milliseconds 300
  Write-Output ("foreground window is the app: " + ([LunaInput]::GetForegroundWindow() -eq $window))

  if (-not [LunaInput]::Click($inc)) { throw 'SendInput mouse failed' }
  Wait-Condition { [LunaInput]::Text($count) -eq 'Count: 1' } 'A physical-input mouse click did not reach the button'
  Write-Output 'ok: mouse click via SendInput incremented the count'

  if (-not [LunaInput]::Click($edit)) { throw 'SendInput mouse failed' }
  Start-Sleep -Milliseconds 200
  $typed = [string]::Concat('Luna ',[char]0x6708)
  if (-not [LunaInput]::TypeText($typed)) { throw 'SendInput keyboard failed' }
  Wait-Condition { [LunaInput]::Text($greeting) -eq "Hello, $typed!" } 'Unicode keystrokes did not reach the edit control'
  Write-Output 'ok: Unicode keystrokes via SendInput reached the edit control and the shared core'
  if ((Log-Text).Contains('luna: patch set-text id=4')) { throw 'The edit was echoed back to the input' }
  [void][LunaInput]::SendMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero)
  if (-not $proc.WaitForExit(5000)) { throw 'Close did not stop the process' }
  Write-Output 'Windows physical-input test passed'
} finally {
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
  Remove-Item -Force -ErrorAction SilentlyContinue $log, $err
}
