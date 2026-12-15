# End-to-end check of the TSX todo example (examples/tsx_todo, compiled from
# app.luna.tsx by luna-tsx) on Win32. Needs an interactive desktop session. It
# drives the real native controls with window messages (BM_CLICK, WM_SETTEXT,
# WM_COMMAND, WM_KEYDOWN, WM_CLOSE) and asserts on the control state and on the
# `luna: ...` trace plus the app's own `todos: ...` effect line.
param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaTsx {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int Left,Top,Right,Bottom; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h);
  public static int ClientWidth(IntPtr h) { Rect r; GetClientRect(h, out r); return r.Right - r.Left; }
  public static int ClientHeight(IntPtr h) { Rect r; GetClientRect(h, out r); return r.Bottom - r.Top; }
  public static int Top(IntPtr h) { Rect r; GetWindowRect(h, out r); return r.Top; }
  public delegate bool EnumProc(IntPtr h, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr state);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", EntryPoint="SendMessageW", CharSet=CharSet.Unicode)] public static extern IntPtr SendText(IntPtr h, uint msg, IntPtr w, string text);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowEnabled(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetMenu(IntPtr h);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int ht, bool repaint);
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h,b,b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
}
'@
$log = Join-Path ([IO.Path]::GetTempPath()) ("luna-tsx-" + [guid]::NewGuid().ToString('N') + '.log')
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
function Count-Log([string]$Needle) { ((Log-Text) -split [regex]::Escape($Needle)).Count - 1 }
function Expect-Log([string]$Needle, [int]$Min = 1) {
  Wait-Condition { (Count-Log $Needle) -ge $Min } "trace line missing: $Needle"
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
  # The host creates the window with its default title; the app's title arrives as a set-title patch.
  Wait-Condition { [LunaTsx]::Text($window) -eq 'Luna TSX Todos' } 'Unexpected window title'
  # The window exists before the first batch is applied: wait for the last frame.
  Wait-Condition { (Log-Text).Contains('luna: frame id=1073741833 ') } 'The first mount did not complete'
  Expect-Log 'todos: total=3 open=2 done=1'
  Expect-Log 'luna: patch set-menu window=0 menus=1'
  if ([LunaTsx]::GetMenu($window) -eq [IntPtr]::Zero) { throw 'Native menu bar (GetMenu) was not set' }
  Write-Output 'ok: native menu bar attached'
  # The app declares a 460x560 primary window: the client area (the menu bar is
  # non-client) must open at that logical size, not at the 360x240 host default.
  Expect-Log 'luna: patch set-window-size window=0 size=460x560'
  $dpi = [LunaTsx]::GetDpiForWindow($window); if ($dpi -eq 0) { $dpi = 96 }
  $wantW = [int][Math]::Round(460 * $dpi / 96.0); $wantH = [int][Math]::Round(560 * $dpi / 96.0)
  Wait-Condition { ([LunaTsx]::ClientWidth($window) -eq $wantW) -and ([LunaTsx]::ClientHeight($window) -eq $wantH) } "Client area is $([LunaTsx]::ClientWidth($window))x$([LunaTsx]::ClientHeight($window)), wanted ${wantW}x${wantH}"
  Write-Output "ok: window opened at the declared 460x560 (client ${wantW}x${wantH} px)"

  function Controls {
    $list = [System.Collections.Generic.List[IntPtr]]::new()
    $cb = [LunaTsx+EnumProc]{ param($h,$state) $list.Add($h); return $true }
    [void][LunaTsx]::EnumChildWindows($window,$cb,[IntPtr]::Zero)
    return @($list)
  }
  function Find-Button([string]$Text, [int]$Skip = 0) {
    @(Controls | Where-Object { [LunaTsx]::ClassName($_) -eq 'Button' -and [LunaTsx]::Text($_) -eq $Text }) | Select-Object -Skip $Skip -First 1
  }
  # The Delete button of the topmost row (child enumeration follows z-order, not list order).
  function Top-Delete {
    @(Controls | Where-Object { [LunaTsx]::ClassName($_) -eq 'Button' -and [LunaTsx]::Text($_) -eq 'Delete' }) | Sort-Object { [LunaTsx]::Top($_) } | Select-Object -First 1
  }
  function Click([IntPtr]$h) { [void][LunaTsx]::SendMessage($h,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero) } # BM_CLICK
  $edit = Controls | Where-Object { [LunaTsx]::ClassName($_) -eq 'Edit' } | Select-Object -First 1
  $add = Find-Button 'Add'
  if (!$edit -or !$add) { throw 'Draft input or Add button not found' }
  if ([LunaTsx]::IsWindowEnabled($add)) { throw 'Add should start disabled' }
  Write-Output 'ok: Add starts disabled'
  [void][LunaTsx]::MoveWindow($window,100,100,480,700,$true)

  Write-Output '== type a todo and add it'
  if ([LunaTsx]::SendText($edit,0x000C,[IntPtr]::Zero,'Buy milk') -ne [IntPtr]1) { throw 'WM_SETTEXT failed' }
  Expect-Log 'luna: event text-changed id=17 text="Buy milk"'
  Wait-Condition { [LunaTsx]::IsWindowEnabled($add) } 'Add did not become enabled'
  Click $add
  Expect-Log 'luna: event pressed id=18'
  Expect-Log 'todos: total=4 open=3 done=1'
  Expect-Log 'luna: patch create id=1073741834 parent=25 index=3 kind=row'
  Expect-Log 'luna: patch set-text id=7 text="4"'
  Wait-Condition { Find-Button 'Buy milk' } 'The new row did not get a native control'
  Write-Output 'ok: one keyed row was appended'

  Write-Output '== toggle, filter, delete, clear completed'
  Click (Find-Button 'Compile it to MoonBit')
  Expect-Log 'luna: event toggled id='
  Expect-Log 'todos: total=4 open=2 done=2'
  Click (Find-Button 'Open')
  Expect-Log 'luna: event pressed id=21'
  Expect-Log 'luna: patch set-enabled id=21 enabled=false'
  Expect-Log 'luna: patch set-text id=20 text="All"'
  Wait-Condition { Find-Button 'All' } 'The All button text did not update'
  Click (Find-Button 'All')
  Wait-Condition { @(Controls | Where-Object { [LunaTsx]::ClassName($_) -eq 'Button' -and [LunaTsx]::Text($_) -eq 'Delete' }).Count -eq 4 } 'The rows did not come back after the filter change'
  Expect-Log 'luna: frame id=1073741842 '
  Start-Sleep -Milliseconds 300
  Click (Top-Delete)
  Expect-Log 'todos: total=3 open=2 done=1' 2
  [void][LunaTsx]::PostMessage($window,0x0111,[IntPtr]1,[IntPtr]::Zero) # WM_COMMAND menu id 1 (Clear completed)
  Expect-Log 'luna: event menu-selected id=1'
  Expect-Log 'todos: total=2 open=2 done=0'

  Write-Output '== the skeleton was built once'
  foreach ($id in 3,4,15,17,18,24) {
    if ((Count-Log "luna: patch create id=$id ") -ne 1) { throw "static element id=$id was created more than once" }
  }
  Write-Output 'ok: every static element was created exactly once'

  Write-Output '== clean close'
  [void][LunaTsx]::PostMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # WM_CLOSE
  if (-not $proc.WaitForExit(5000)) { throw 'Close did not stop the process' }
  if ($proc.ExitCode -ne 0) { throw "Nonzero exit: $($proc.ExitCode)" }
  Expect-Log 'luna: close'
  Write-Output 'Windows TSX app end-to-end passed'
} finally {
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
  Remove-Item -Force -ErrorAction SilentlyContinue $log, $err
}
