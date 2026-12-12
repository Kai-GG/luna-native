# End-to-end check of the sample app on Win32. Needs an interactive desktop
# session. It drives the real native controls with window messages (BM_CLICK,
# WM_SETTEXT, WM_COMMAND, WM_CLOSE, MoveWindow) and asserts both on the control
# state and on the `luna: ...` trace the app prints with --trace. This is not
# physical keyboard or mouse input.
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
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindow(string cls, string title);
  [DllImport("user32.dll")] public static extern IntPtr GetMenu(IntPtr h);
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
  Wait-Condition { (Log-Text).Contains('luna: frame id=19 ') } 'The first mount did not complete'
  Expect-Log 'luna: theme '
  Expect-Log 'luna: patch set-icon window=0 size=16x16'
  Expect-Log 'luna: patch set-menu window=0 menus=1'
  Expect-Log 'luna: patch set-cursor id=3 cursor="pointer"'
  if ([LunaApp]::SendMessage($window, 0x007F, [IntPtr]::Zero, [IntPtr]::Zero) -eq [IntPtr]::Zero) { throw 'Native window icon (WM_GETICON) was not set' }
  if ([LunaApp]::GetMenu($window) -eq [IntPtr]::Zero) { throw 'Native menu bar (GetMenu) was not set' }
  Write-Output 'ok: native Win32 icon and menu bar attached'

  $children = [System.Collections.Generic.List[IntPtr]]::new()
  $cb = [LunaApp+EnumProc]{ param($h,$state) $children.Add($h); return $true }
  [void][LunaApp]::EnumChildWindows($window,$cb,[IntPtr]::Zero)
  $statics = @($children | Where-Object { [LunaApp]::ClassName($_) -eq 'Static' })
  $buttons = @($children | Where-Object { [LunaApp]::ClassName($_) -eq 'Button' })
  $edits = @($children | Where-Object { [LunaApp]::ClassName($_) -eq 'Edit' })
  $panel = $children | Where-Object { [LunaApp]::ClassName($_) -eq 'LunaNativeScroll' } | Select-Object -First 1
  # 5 static (count, greeting, notes length, hint, status), 8 button (inc, reset, shout, lock, confirm-close, inspector, clipboard, alert), 2 edit
  if ($statics.Count -ne 5 -or $buttons.Count -ne 8 -or $edits.Count -ne 2 -or !$panel) { throw "Unexpected controls: $($statics.Count) static, $($buttons.Count) button, $($edits.Count) edit" }
  $edit = $edits | Where-Object { ([LunaApp]::GetWindowLong($_, -16) -band 0x4) -eq 0 } | Select-Object -First 1
  $notes = $edits | Where-Object { ([LunaApp]::GetWindowLong($_, -16) -band 0x4) -ne 0 } | Select-Object -First 1
  $count = $statics | Where-Object { [LunaApp]::Text($_).StartsWith('Count:') } | Select-Object -First 1
  $greeting = $statics | Where-Object { $t = [LunaApp]::Text($_); $t -eq 'Type your name' -or $t.StartsWith('Hello') } | Select-Object -First 1
  $notesLength = $statics | Where-Object { [LunaApp]::Text($_).StartsWith('Notes length:') } | Select-Object -First 1
  $inc = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Increment' } | Select-Object -First 1
  $reset = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Reset' } | Select-Object -First 1
  $shout = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Shout' } | Select-Object -First 1
  $lock = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Lock counter' } | Select-Object -First 1
  $guard = $buttons | Where-Object { [LunaApp]::Text($_) -eq 'Confirm close' } | Select-Object -First 1
  if (!$count -or !$greeting -or !$inc -or !$reset -or !$shout -or !$lock -or !$guard -or !$notesLength -or !$edit -or !$notes) { throw 'Controls not identified by text' }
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
  Wait-Condition {
    $g17 = Last-Match 'luna: frame id=17 x=(-?\d+) y=(-?\d+) w=(\d+) h=(\d+)'
    $g18 = Last-Match 'luna: frame id=18 x=(-?\d+) y=(-?\d+) w=(\d+) h=(\d+)'
    $g19 = Last-Match 'luna: frame id=19 x=(-?\d+) y=(-?\d+) w=(\d+) h=(\d+)'
    $g17 -and $g18 -and $g19 -and
      ([int]$g17[2].Value -eq [int]$g18[2].Value) -and ([int]$g18[2].Value -eq [int]$g19[2].Value) -and
      ([int]$g18[1].Value -eq ([int]$g17[1].Value + [int]$g17[3].Value + 6)) -and
      ([int]$g19[1].Value -eq ([int]$g18[1].Value + [int]$g18[3].Value + 6))
  } 'CSS Grid action bar frames misaligned'
  $g17 = Last-Match 'luna: frame id=17 x=(-?\d+) y=(-?\d+) w=(\d+) h=(\d+)'
  $g18 = Last-Match 'luna: frame id=18 x=(-?\d+) y=(-?\d+) w=(\d+) h=(\d+)'
  $g19 = Last-Match 'luna: frame id=19 x=(-?\d+) y=(-?\d+) w=(\d+) h=(\d+)'
  Write-Output "ok: CSS Grid action bar aligned (w=$($g17[3].Value),$($g18[3].Value),$($g19[3].Value) gap=6)"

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

  # Checkbox, toggle, textarea.
  [void][LunaApp]::SendMessage($shout,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Expect-Log 'luna: event toggled id=9 checked=true'
  Wait-Condition { [LunaApp]::Text($greeting) -eq "Hello, $name!".ToUpperInvariant() } 'Shout did not upper-case the greeting'
  if ([LunaApp]::SendMessage($shout,0x00F0,[IntPtr]::Zero,[IntPtr]::Zero) -ne [IntPtr]1) { throw 'The checkbox is not checked' }
  if ((Log-Text).Contains('luna: patch set-checked id=9')) { throw 'The checkbox state was echoed back' }
  [void][LunaApp]::SendMessage($lock,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Expect-Log 'luna: event toggled id=10 checked=true'
  Expect-Log 'luna: patch set-enabled id=3 enabled=false'
  Wait-Condition { -not [LunaApp]::IsWindowEnabled($inc) } 'Lock did not disable the Increment button'
  Write-Output 'ok: the locked Increment button is disabled'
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

  # Scrolling.
  Expect-Log ' content='
  $before = [LunaApp]::ClientY($panel, $lock)
  [void][LunaApp]::SendMessage($panel,0x0115,[IntPtr]1,[IntPtr]::Zero)  # WM_VSCROLL SB_LINEDOWN
  Expect-Log 'luna: event scrolled id=8'
  Wait-Condition { [LunaApp]::ClientY($panel, $lock) -lt $before } 'Scrolling did not move the content'
  Write-Output 'ok: the scroll container moved its content'
  if ((Log-Text).Contains('luna: patch scroll-to')) { throw 'The scroll offset was echoed back' }

  # Desktop integration: menu commands, clipboard, multi-window, title, message dialog, close veto.
  [void][LunaApp]::PostMessage($window,0x0111,[IntPtr]101,[IntPtr]::Zero) # WM_COMMAND id_menu_reset
  Expect-Log 'luna: event menu-selected id=101'
  [void][LunaApp]::PostMessage($window,0x0111,[IntPtr]102,[IntPtr]::Zero) # WM_COMMAND id_menu_clipboard
  Expect-Log 'luna: event menu-selected id=102'
  Expect-Log 'luna: patch set-clipboard text='
  Expect-Log 'luna: event clipboard-read tag=1 text='
  Write-Output 'ok: native menu command and clipboard round-trip'

  [void][LunaApp]::PostMessage($window,0x0111,[IntPtr]103,[IntPtr]::Zero) # WM_COMMAND id_menu_inspector
  Expect-Log 'luna: patch open-window id=1 title="Luna Inspector" size=280x180'
  Expect-Log 'luna: frame id=22 '
  $sub = [IntPtr]::Zero
  Wait-Condition { $script:sub = [LunaApp]::FindWindow('LunaNativePrototype', 'Luna Inspector'); $script:sub -ne [IntPtr]::Zero } 'Secondary window did not appear'
  $subChildren = [System.Collections.Generic.List[IntPtr]]::new()
  $subCb = [LunaApp+EnumProc]{ param($h,$state) $subChildren.Add($h); return $true }
  [void][LunaApp]::EnumChildWindows($sub,$subCb,[IntPtr]::Zero)
  $subInc = $subChildren | Where-Object { [LunaApp]::Text($_) -eq 'Increment from Inspector' } | Select-Object -First 1
  $subRename = $subChildren | Where-Object { [LunaApp]::Text($_) -eq 'Rename Main' } | Select-Object -First 1
  if (!$subInc -or !$subRename) { throw 'Secondary window buttons not found' }
  [void][LunaApp]::SendMessage($subInc,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Expect-Log 'luna: event pressed id=22'
  Wait-Condition { [LunaApp]::Text($count) -eq 'Count: 1' } 'Secondary window button did not update primary count'
  [void][LunaApp]::SendMessage($subRename,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Expect-Log 'luna: patch set-title window=0 title="Luna Native - Active"'
  Wait-Condition { [LunaApp]::Text($window) -eq 'Luna Native - Active' } 'Primary window title did not update'
  Write-Output 'ok: secondary window updated shared count and renamed primary window'
  [void][LunaApp]::PostMessage($sub,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # WM_CLOSE on window 1
  Expect-Log 'luna: event close-requested window=1'
  Expect-Log 'luna: patch close-window id=1'
  Write-Output 'ok: secondary window closed cleanly'

  # Native MessageBoxW dialog (PostMessage so this script does not block while modal).
  [void][LunaApp]::PostMessage($window,0x0111,[IntPtr]104,[IntPtr]::Zero) # WM_COMMAND id_menu_alert
  Expect-Log 'luna: patch message-dialog tag=2'
  $dlg = [IntPtr]::Zero
  Wait-Condition { $script:dlg = [LunaApp]::FindWindow('#32770', 'Luna Alert'); $script:dlg -ne [IntPtr]::Zero } 'MessageBoxW dialog did not appear'
  $dlgChildren = [System.Collections.Generic.List[IntPtr]]::new()
  $dlgCb = [LunaApp+EnumProc]{ param($h,$state) $dlgChildren.Add($h); return $true }
  [void][LunaApp]::EnumChildWindows($dlg,$dlgCb,[IntPtr]::Zero)
  $okBtn = $dlgChildren | Where-Object { [LunaApp]::ClassName($_) -eq 'Button' } | Select-Object -First 1
  if (!$okBtn) { throw 'MessageBoxW OK button not found' }
  [void][LunaApp]::PostMessage($okBtn,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero) # BM_CLICK on OK button
  Expect-Log 'luna: event dialog-result tag=2 ok=true value=""'
  Write-Output 'ok: native MessageBoxW opened and accepted'

  # Close veto and clean close.
  [void][LunaApp]::SendMessage($guard,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Expect-Log 'luna: event toggled id=14 checked=true'
  [void][LunaApp]::PostMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # first WM_CLOSE -> vetoed
  Expect-Log 'luna: event close-requested window=0'
  Expect-Log 'luna: patch set-text id=15 text="Close cancelled"'
  $proc.Refresh()
  if ($proc.HasExited) { throw 'Process exited despite cancel_close' }
  Write-Output 'ok: first close was vetoed and window stayed open'
  [void][LunaApp]::PostMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # second WM_CLOSE -> exits
  if (-not $proc.WaitForExit(5000)) { throw 'Close did not stop the process' }
  if ($proc.ExitCode -ne 0) { throw "Nonzero exit: $($proc.ExitCode)" }
  Expect-Log 'luna: close'
  Write-Output 'Windows app end-to-end passed'
} finally {
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
  Remove-Item -Force -ErrorAction SilentlyContinue $log, $err
}

# Repeat with a forced 150% display scale (LUNA_FORCE_SCALE).
if ($ExpectScale -eq 0 -and $env:LUNA_SKIP_SCALE_PASS -ne '1') {
  Write-Output '== forced 150% scale pass'
  $env:LUNA_FORCE_SCALE = '150'
  try { & $PSCommandPath -Executable $Executable -ExpectScale 150 } finally { Remove-Item Env:LUNA_FORCE_SCALE -ErrorAction SilentlyContinue }
}
