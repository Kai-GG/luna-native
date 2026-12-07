# End-to-end check of the sample app on Win32. Needs an interactive desktop
# session. It drives the real native controls with window messages (BM_CLICK,
# WM_SETTEXT, WM_CLOSE, MoveWindow) and asserts both on the control state and
# on the `luna: ...` trace the app prints with --trace. This is not physical
# keyboard or mouse input.
param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaApp {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int Left,Top,Right,Bottom; }
  [StructLayout(LayoutKind.Sequential)] public struct Point { public int X,Y; }
  public delegate bool EnumProc(IntPtr h, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr state);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", EntryPoint="SendMessageW", CharSet=CharSet.Unicode)] public static extern IntPtr SendText(IntPtr h, uint msg, IntPtr w, string text);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int ht, bool repaint);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool ScreenToClient(IntPtr h, ref Point p);
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h,b,b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
  // True if the child sits at x,y with size w,h in the parent's client area.
  public static bool Frame(IntPtr parent, IntPtr child, int x, int y, int w, int h) {
    Rect r; if (!GetWindowRect(child, out r)) return false;
    var p = new Point { X = r.Left, Y = r.Top };
    if (!ScreenToClient(parent, ref p)) return false;
    return p.X == x && p.Y == y && r.Right - r.Left == w && r.Bottom - r.Top == h;
  }
  public static int ClientWidth(IntPtr parent) { Rect c; GetClientRect(parent, out c); return c.Right - c.Left; }
}
'@
$log = Join-Path ([IO.Path]::GetTempPath()) ("luna-app-" + [guid]::NewGuid().ToString('N') + '.log')
$err = "$log.err"
# The app holds the log open for writing, so open it with shared access.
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
function Expect-Log([string]$Needle) {
  Wait-Condition { (Log-Text).Contains($Needle) } "trace line missing: $Needle"
  Write-Output "ok: $Needle"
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
  if ([LunaApp]::Text($window) -ne 'Luna Native') { throw 'Unexpected window title' }
  # The window exists before the first batch is applied: wait for the last frame.
  Wait-Condition { (Log-Text).Contains('luna: frame id=5 ') } 'The first mount did not complete'
  $children = [System.Collections.Generic.List[IntPtr]]::new()
  $cb = [LunaApp+EnumProc]{ param($h,$state) $children.Add($h); return $true }
  [void][LunaApp]::EnumChildWindows($window,$cb,[IntPtr]::Zero)
  $statics = @($children | Where-Object { [LunaApp]::ClassName($_) -eq 'Static' })
  $buttons = @($children | Where-Object { [LunaApp]::ClassName($_) -eq 'Button' })
  $edit = $children | Where-Object { [LunaApp]::ClassName($_) -eq 'Edit' } | Select-Object -First 1
  if ($statics.Count -ne 2 -or $buttons.Count -ne 2 -or !$edit) { throw "Unexpected controls: $($statics.Count) static, $($buttons.Count) button" }
  $count = $statics | Where-Object { [LunaApp]::Text($_).StartsWith('Count:') } | Select-Object -First 1
  $greeting = $statics | Where-Object { -not [LunaApp]::Text($_).StartsWith('Count:') } | Select-Object -First 1
  $inc = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Increment' } | Select-Object -First 1
  $reset = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Reset' } | Select-Object -First 1
  if (!$count -or !$greeting -or !$inc -or !$reset) { throw 'Controls not identified by text' }
  Expect-Log 'luna: patch create id=2 parent=1 index=0 kind=label text="Count: 0"'
  if ([LunaApp]::Text($greeting) -ne 'Type your name') { throw 'Wrong initial greeting' }

  # Resize, then check the native frames equal the shared layout.
  function Check-Layout([int]$expectedWidth) {
    $w = [LunaApp]::ClientWidth($window)
    $usable = $w - 8; $first = [int][math]::Ceiling($usable / 2.0); $second = $usable - $first
    Wait-Condition {
      [LunaApp]::Frame($window,$count,0,0,$w,32) -and
      [LunaApp]::Frame($window,$inc,0,40,$first,36) -and
      [LunaApp]::Frame($window,$reset,$first + 8,40,$second,36) -and
      [LunaApp]::Frame($window,$edit,0,84,$w,32) -and
      [LunaApp]::Frame($window,$greeting,0,124,$w,32)
    } "Native frames differ from the shared layout at client width $w"
    Write-Output "ok: native frames match the shared layout at client width $w"
  }
  Check-Layout 0
  if (-not [LunaApp]::MoveWindow($window,100,100,600,400,$true)) { throw 'Resize failed' }
  Expect-Log 'luna: event resized'
  Check-Layout 0

  # Buttons.
  [void][LunaApp]::SendMessage($inc,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero) # BM_CLICK
  Expect-Log 'luna: event pressed id=3'
  Wait-Condition { [LunaApp]::Text($count) -eq 'Count: 1' } 'Increment did not update the native label'
  [void][LunaApp]::SendMessage($inc,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Wait-Condition { [LunaApp]::Text($count) -eq 'Count: 2' } 'Second increment failed'
  [void][LunaApp]::SendMessage($reset,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Wait-Condition { [LunaApp]::Text($count) -eq 'Count: 0' } 'Reset failed'
  Expect-Log 'luna: event pressed id=7'

  # Text input with a non-BMP character (WM_SETTEXT, so the edit notifies EN_CHANGE).
  $name = [string]::Concat([char]0x4f60,[char]0x597d,' ',[char]0xd83c,[char]0xdf19)
  if ([LunaApp]::SendText($edit,0x000C,[IntPtr]::Zero,$name) -ne [IntPtr]1) { throw 'WM_SETTEXT failed' }
  Wait-Condition { [LunaApp]::Text($greeting) -eq "Hello, $name!" } 'Unicode edit did not update the greeting'
  Expect-Log 'luna: event text-changed id=4'
  if ((Log-Text).Contains('luna: patch set-text id=4')) { throw 'The edit was echoed back to the input' }
  Write-Output 'ok: edit not echoed back'

  # Shrink again.
  if (-not [LunaApp]::MoveWindow($window,100,100,360,240,$true)) { throw 'Shrink failed' }
  Check-Layout 0

  [void][LunaApp]::SendMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # WM_CLOSE
  if (-not $proc.WaitForExit(5000)) { throw 'Close did not stop the process' }
  if ($proc.ExitCode -ne 0) { throw "Nonzero exit: $($proc.ExitCode)" }
  Expect-Log 'luna: event closed'
  Write-Output 'Windows app end-to-end passed'
} finally {
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
  Remove-Item -Force -ErrorAction SilentlyContinue $log, $err
}
