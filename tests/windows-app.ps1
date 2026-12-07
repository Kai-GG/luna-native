# End-to-end check of the sample app on Win32. Needs an interactive desktop
# session. It drives the real native controls with window messages (BM_CLICK,
# WM_SETTEXT, WM_CLOSE, MoveWindow) and asserts both on the control state and
# on the `luna: ...` trace the app prints with --trace. This is not physical
# keyboard or mouse input.
# Native frames are compared with the frames in the trace, converted from
# logical to physical pixels with the scale the app reports (`luna: scale N`);
# with -ExpectScale N the app must report exactly that scale (the app takes
# the LUNA_FORCE_SCALE environment variable as a test override).
param([Parameter(Mandatory=$true)][string]$Executable, [int]$ExpectScale = 0)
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
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowEnabled(IntPtr h);
  [DllImport("user32.dll")] public static extern int GetWindowLong(IntPtr h, int index);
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
  // The y of the child in the parent's client area.
  public static int ClientY(IntPtr parent, IntPtr child) {
    Rect r; GetWindowRect(child, out r);
    var p = new Point { X = r.Left, Y = r.Top }; ScreenToClient(parent, ref p); return p.Y;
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
  $edits = @($children | Where-Object { [LunaApp]::ClassName($_) -eq 'Edit' })
  $panel = $children | Where-Object { [LunaApp]::ClassName($_) -eq 'LunaNativeScroll' } | Select-Object -First 1
  # 4 static (count, greeting, notes length, hint), 4 button (increment, reset, shout, lock), 2 edit
  if ($statics.Count -ne 4 -or $buttons.Count -ne 4 -or $edits.Count -ne 2 -or !$panel) { throw "Unexpected controls: $($statics.Count) static, $($buttons.Count) button, $($edits.Count) edit" }
  $edit = $edits | Where-Object { ([LunaApp]::GetWindowLong($_, -16) -band 0x4) -eq 0 } | Select-Object -First 1   # not ES_MULTILINE
  $notes = $edits | Where-Object { ([LunaApp]::GetWindowLong($_, -16) -band 0x4) -ne 0 } | Select-Object -First 1
  $count = $statics | Where-Object { [LunaApp]::Text($_).StartsWith('Count:') } | Select-Object -First 1
  $greeting = $statics | Where-Object { $t = [LunaApp]::Text($_); $t -eq 'Type your name' -or $t.StartsWith('Hello') } | Select-Object -First 1
  $notesLength = $statics | Where-Object { [LunaApp]::Text($_).StartsWith('Notes length:') } | Select-Object -First 1
  $inc = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Increment' } | Select-Object -First 1
  $reset = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Reset' } | Select-Object -First 1
  $shout = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Shout' } | Select-Object -First 1
  $lock = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Lock counter' } | Select-Object -First 1
  if (!$count -or !$greeting -or !$inc -or !$reset -or !$shout -or !$lock -or !$notesLength -or !$edit -or !$notes) { throw 'Controls not identified by text' }
  Expect-Log 'luna: patch create id=2 parent=1 index=0 kind=label text="Count: 0"'
  if ([LunaApp]::Text($greeting) -ne 'Type your name') { throw 'Wrong initial greeting' }

  # Frames in the trace are logical pixels; native rects are physical.
  function Last-Match([string]$Pattern) {
    $m = [regex]::Matches((Log-Text), $Pattern)
    if ($m.Count -eq 0) { return $null }
    return $m[$m.Count - 1].Groups
  }
  function Scale-Now { $g = Last-Match 'luna: scale (\d+)'; if ($g) { [int]$g[1].Value } else { 0 } }
  function Px([int]$v, [int]$s) { [int][math]::Floor(($v * $s + 50) / 100.0) }
  function Frame-Matches([IntPtr]$control, [int]$id, [int]$s) {
    $g = Last-Match "luna: frame id=$id x=(-?\d+) y=(-?\d+) w=(\d+) h=(\d+)"
    if (-not $g) { return $false }
    $x = [int]$g[1].Value; $y = [int]$g[2].Value; $w = [int]$g[3].Value; $h = [int]$g[4].Value
    $x0 = Px $x $s; $y0 = Px $y $s; $x1 = Px ($x + $w) $s; $y1 = Px ($y + $h) $s
    return [LunaApp]::Frame($window, $control, $x0, $y0, $x1 - $x0, $y1 - $y0)
  }
  function Check-Layout {
    Wait-Condition {
      $s = Scale-Now
      if ($s -le 0) { return $false }
      $vp = Last-Match 'luna: viewport (\d+)x(\d+)'
      if (-not $vp) { return $false }
      # the trace has caught up with the window's current size
      if ([int]$vp[1].Value -ne [int][math]::Floor(([LunaApp]::ClientWidth($window) * 100 + $s / 2) / $s)) { return $false }
      (Frame-Matches $count 2 $s) -and (Frame-Matches $inc 3 $s) -and (Frame-Matches $reset 7 $s) -and
      (Frame-Matches $edit 4 $s) -and (Frame-Matches $greeting 5 $s) -and (Frame-Matches $panel 8 $s)
    } 'Native frames differ from the frames in the trace'
    Write-Output "ok: native frames match the traced layout at scale $(Scale-Now)"
  }
  $reported = Scale-Now
  if ($reported -lt 100) { throw "The app did not report a scale: $reported" }
  if ($ExpectScale -gt 0 -and $reported -ne $ExpectScale) { throw "Expected scale $ExpectScale, the app reported $reported" }
  Write-Output "display scale reported by the app: $reported%"
  $heights = @(2,3,4,5) | ForEach-Object { (Last-Match "luna: frame id=$_ x=-?\d+ y=-?\d+ w=\d+ h=(\d+)")[1].Value }
  if (($heights | Where-Object { [int]$_ -lt 10 }).Count -gt 0) { throw "Measured heights look empty: $($heights -join ',')" }
  Write-Output "ok: GDI-measured heights (logical px): $($heights -join ', ')"
  Check-Layout
  if (-not [LunaApp]::MoveWindow($window,100,100,600,400,$true)) { throw 'Resize failed' }
  Expect-Log 'luna: event resized'
  Check-Layout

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
  Check-Layout

  # Checkbox, toggle, textarea (native messages: BM_CLICK, BM_GETCHECK, WM_SETTEXT).
  [void][LunaApp]::SendMessage($shout,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Expect-Log 'luna: event toggled id=9 checked=true'
  Wait-Condition { [LunaApp]::Text($greeting) -eq "Hello, $name!".ToUpperInvariant() } 'Shout did not upper-case the greeting'
  if ([LunaApp]::SendMessage($shout,0x00F0,[IntPtr]::Zero,[IntPtr]::Zero) -ne [IntPtr]1) { throw 'The checkbox is not checked' }  # BM_GETCHECK
  if ((Log-Text).Contains('luna: patch set-checked id=9')) { throw 'The checkbox state was echoed back' }
  [void][LunaApp]::SendMessage($lock,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Expect-Log 'luna: event toggled id=10 checked=true'
  Expect-Log 'luna: patch set-enabled id=3 enabled=false'
  Wait-Condition { -not [LunaApp]::IsWindowEnabled($inc) } 'Lock did not disable the Increment button'
  Write-Output 'ok: the locked Increment button is disabled'
  # EN_CHANGE is not sent for WM_SETTEXT on a multi-line EDIT, so insert with EM_REPLACESEL.
  [void][LunaApp]::SendText($notes,0x00C2,[IntPtr]1,"a`r`nb")
  Expect-Log 'luna: event text-changed id=11 text="a\nb"'
  Wait-Condition { [LunaApp]::Text($notesLength) -eq 'Notes length: 3' } 'The notes label did not follow the textarea'

  # Keys reach the core as KeyPressed; Escape focuses the name input, Tab moves on.
  [void][LunaApp]::PostMessage($edit,0x0100,[IntPtr]0x1B,[IntPtr]1)  # WM_KEYDOWN VK_ESCAPE
  Expect-Log 'luna: event key-pressed key="Escape" mods=0'
  Expect-Log 'luna: patch focus id=4'
  [void][LunaApp]::PostMessage($edit,0x0100,[IntPtr]0x09,[IntPtr]1)  # WM_KEYDOWN VK_TAB
  Expect-Log 'luna: event key-pressed key="Tab" mods=0'
  Expect-Log 'luna: patch focus id=9'

  # Scrolling: the content is taller than the scroll area at this window size.
  Expect-Log ' content='
  $before = [LunaApp]::ClientY($panel, $lock)
  [void][LunaApp]::SendMessage($panel,0x0115,[IntPtr]1,[IntPtr]::Zero)  # WM_VSCROLL SB_LINEDOWN
  Expect-Log 'luna: event scrolled id=8'
  Wait-Condition { [LunaApp]::ClientY($panel, $lock) -lt $before } 'Scrolling did not move the content'
  Write-Output 'ok: the scroll container moved its content'
  if ((Log-Text).Contains('luna: patch scroll-to')) { throw 'The scroll offset was echoed back' }

  [void][LunaApp]::SendMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # WM_CLOSE
  if (-not $proc.WaitForExit(5000)) { throw 'Close did not stop the process' }
  if ($proc.ExitCode -ne 0) { throw "Nonzero exit: $($proc.ExitCode)" }
  Expect-Log 'luna: event closed'
  Write-Output 'Windows app end-to-end passed'
} finally {
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
  Remove-Item -Force -ErrorAction SilentlyContinue $log, $err
}

# The workflow runs this script once; repeat it with a forced 150% display
# scale (the app's LUNA_FORCE_SCALE test override) so the scale path is
# covered too. Set LUNA_SKIP_SCALE_PASS=1 to skip.
if ($ExpectScale -eq 0 -and $env:LUNA_SKIP_SCALE_PASS -ne '1') {
  Write-Output '== forced 150% scale pass'
  $env:LUNA_FORCE_SCALE = '150'
  try { & $PSCommandPath -Executable $Executable -ExpectScale 150 } finally { Remove-Item Env:LUNA_FORCE_SCALE -ErrorAction SilentlyContinue }
}
