# End-to-end check of the widgets gallery (examples/widgets, compiled from
# app.luna.tsx by luna-tsx) on Win32. Needs an interactive desktop session. It
# drives the real native controls (window messages for the combo box, the
# trackbar and the check box; SendInput for the right-click menu and the
# keyboard shortcuts) and asserts on the control state, on pixels read back with
# PrintWindow and on the `luna: ...` trace: images decoded by GDI+ (PNG, JPEG,
# raw RGBA, a corrupt file), COMBOBOX, msctls_trackbar32, msctls_progress32,
# the TrackPopupMenu context menu, the shortcuts and the keyed <For> reorder
# that must move the native windows instead of recreating them.
param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaW {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int Left,Top,Right,Bottom; }
  [StructLayout(LayoutKind.Sequential)] public struct MOUSEINPUT { public int dx,dy; public uint mouseData,dwFlags,time; public IntPtr extra; }
  [StructLayout(LayoutKind.Sequential)] public struct KEYBDINPUT { public ushort wVk,wScan; public uint dwFlags,time; public IntPtr extra; }
  [StructLayout(LayoutKind.Explicit)] public struct U { [FieldOffset(0)] public MOUSEINPUT mi; [FieldOffset(0)] public KEYBDINPUT ki; }
  [StructLayout(LayoutKind.Sequential)] public struct INPUT { public uint type; public U u; }
  public delegate bool EnumProc(IntPtr h, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr state);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", EntryPoint="SendMessageW", CharSet=CharSet.Unicode)] public static extern IntPtr SendText(IntPtr h, uint msg, IntPtr w, string text);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll", EntryPoint="SendMessageW", CharSet=CharSet.Unicode)] public static extern IntPtr GetTextMsg(IntPtr h, uint msg, IntPtr w, StringBuilder text);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetMenu(IntPtr h);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int ht, bool repaint);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern IntPtr GetDC(IntPtr h);
  [DllImport("user32.dll")] public static extern int ReleaseDC(IntPtr h, IntPtr hdc);
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, INPUT[] inputs, int size);
  [DllImport("gdi32.dll")] public static extern IntPtr CreateCompatibleDC(IntPtr hdc);
  [DllImport("gdi32.dll")] public static extern IntPtr CreateCompatibleBitmap(IntPtr hdc, int w, int h);
  [DllImport("gdi32.dll")] public static extern IntPtr SelectObject(IntPtr hdc, IntPtr obj);
  [DllImport("gdi32.dll")] public static extern uint GetPixel(IntPtr hdc, int x, int y);
  [DllImport("gdi32.dll")] public static extern bool DeleteDC(IntPtr hdc);
  [DllImport("gdi32.dll")] public static extern bool DeleteObject(IntPtr obj);
  // an EDIT keeps its text in its own process: ask it with WM_GETTEXT (GetWindowText cannot read it from here)
  public static string EditText(IntPtr h) { var b = new StringBuilder(512); GetTextMsg(h,0x000D,(IntPtr)512,b); return b.ToString(); }
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h,b,b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
  public static int ClientWidth(IntPtr h) { Rect r; GetClientRect(h, out r); return r.Right - r.Left; }
  public static int ClientHeight(IntPtr h) { Rect r; GetClientRect(h, out r); return r.Bottom - r.Top; }
  public static int Top(IntPtr h) { Rect r; GetWindowRect(h, out r); return r.Top; }
  public static int CenterX(IntPtr h) { Rect r; GetWindowRect(h, out r); return (r.Left + r.Right) / 2; }
  public static int CenterY(IntPtr h) { Rect r; GetWindowRect(h, out r); return (r.Top + r.Bottom) / 2; }
  // rrggbb of a client pixel of a window, rendered with PrintWindow into a memory DC
  public static string Pixel(IntPtr h, int x, int y) {
    Rect r; GetClientRect(h, out r);
    IntPtr screen = GetDC(IntPtr.Zero);
    IntPtr mem = CreateCompatibleDC(screen);
    IntPtr bmp = CreateCompatibleBitmap(screen, r.Right, r.Bottom);
    IntPtr old = SelectObject(mem, bmp);
    PrintWindow(h, mem, 1);
    uint c = GetPixel(mem, x, y);
    SelectObject(mem, old); DeleteObject(bmp); DeleteDC(mem); ReleaseDC(IntPtr.Zero, screen);
    if (c == 0xFFFFFFFF) return "outside";
    return String.Format("{0:x2}{1:x2}{2:x2}", c & 0xFF, (c >> 8) & 0xFF, (c >> 16) & 0xFF);
  }
  static uint Send(INPUT i) { return SendInput(1, new INPUT[] { i }, Marshal.SizeOf(typeof(INPUT))); }
  public static void Key(ushort vk, bool down) {
    var i = new INPUT { type = 1 }; i.u.ki.wVk = vk; i.u.ki.dwFlags = down ? 0u : 2u; Send(i);
  }
  public static void Chord(ushort[] mods, ushort key) {
    foreach (var m in mods) { Key(m, true); System.Threading.Thread.Sleep(30); }
    Key(key, true); System.Threading.Thread.Sleep(30); Key(key, false); System.Threading.Thread.Sleep(30);
    for (int k = mods.Length - 1; k >= 0; k--) { Key(mods[k], false); System.Threading.Thread.Sleep(30); }
  }
}
'@
$log = Join-Path ([IO.Path]::GetTempPath()) ("luna-widgets-" + [guid]::NewGuid().ToString('N') + '.log')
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
$personalize = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$origLight = (Get-ItemProperty -Path $personalize -Name AppsUseLightTheme -ErrorAction SilentlyContinue).AppsUseLightTheme
$startDark = ($origLight -eq 0)
$surface = if ($startDark) { '111827' } else { 'f3f4f6' }
$proc = Start-Process -FilePath $Executable -ArgumentList '--trace' -PassThru -RedirectStandardOutput $log -RedirectStandardError $err
try {
  $deadline = [DateTime]::UtcNow.AddSeconds(20)
  do {
    Start-Sleep -Milliseconds 100; $proc.Refresh()
    if ($proc.HasExited) { throw "Application exited: $($proc.ExitCode)" }
    $window = $proc.MainWindowHandle
  } while ($window -eq [IntPtr]::Zero -and [DateTime]::UtcNow -lt $deadline)
  if ($window -eq [IntPtr]::Zero) { throw 'No window in this desktop session' }
  Wait-Condition { [LunaW]::Text($window) -eq 'Luna Widgets' } 'Unexpected window title'
  Wait-Condition { (Log-Text).Contains('luna: frame id=1073741832 ') } 'The first mount did not complete'

  Write-Output '== mount: widgets are created, decoded by GDI+ and their state follows'
  Expect-Log 'luna: patch create id=7 parent=6 index=0 kind=image'
  Expect-Log 'luna: patch set-image id=7 source=encoded format=png bytes=79'
  Expect-Log 'luna: patch set-image id=8 source=encoded format=jpeg bytes=214'
  Expect-Log 'luna: patch set-image-fit id=8 fit=cover'
  Expect-Log 'luna: patch set-image id=9 source=rgba size=2x2 bytes=16'
  Expect-Log 'luna: patch create id=16 parent=14 index=1 kind=select'
  Expect-Log 'luna: patch set-options id=16 options="Light","Dark","System"'
  Expect-Log 'luna: patch set-range id=19 min=0 max=100 step=5'
  Expect-Log 'luna: patch set-value id=19 value=40'
  Expect-Log 'luna: patch set-progress id=21 value=0.4 indeterminate=false'
  Expect-Log 'luna: patch set-context-menu id=24 items=4'
  Expect-Log 'luna: event image-decoded id=7 size=16x8'
  Expect-Log 'luna: event image-decoded id=8 size=32x16'
  Expect-Log 'luna: event image-decoded id=9 size=2x2'
  Expect-Log 'luna: event image-decoded id=10 size=0x0'
  Expect-Log 'luna: patch set-text id=12 text="png 16x8, jpeg 32x16, corrupt rejected"'
  Expect-Log 'luna: patch set-window-size window=0 size=520x680'
  $dpi = [LunaW]::GetDpiForWindow($window); if ($dpi -eq 0) { $dpi = 96 }
  $wantW = [int][Math]::Round(520 * $dpi / 96.0); $wantH = [int][Math]::Round(680 * $dpi / 96.0)
  Wait-Condition { ([LunaW]::ClientWidth($window) -eq $wantW) -and ([LunaW]::ClientHeight($window) -eq $wantH) } "Client area is $([LunaW]::ClientWidth($window))x$([LunaW]::ClientHeight($window)), wanted ${wantW}x${wantH}"
  Write-Output "ok: window opened at the declared 520x680 (client ${wantW}x${wantH} px)"
  if ([LunaW]::GetMenu($window) -eq [IntPtr]::Zero) { throw 'Native menu bar (GetMenu) was not set' }

  function Controls {
    $list = [System.Collections.Generic.List[IntPtr]]::new()
    $cb = [LunaW+EnumProc]{ param($h,$state) $list.Add($h); return $true }
    [void][LunaW]::EnumChildWindows($window,$cb,[IntPtr]::Zero)
    return @($list)
  }
  function Of-Class([string]$Class) { @(Controls | Where-Object { [LunaW]::ClassName($_) -eq $Class }) }
  function Find-Button([string]$Text) { @(Of-Class 'Button' | Where-Object { [LunaW]::Text($_) -eq $Text }) | Select-Object -First 1 }
  function Click([IntPtr]$h) { [void][LunaW]::SendMessage($h,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero) } # BM_CLICK
  function Make-Long([int]$lo, [int]$hi) { [IntPtr](($hi -shl 16) -bor ($lo -band 0xFFFF)) }

  Write-Output '== the native controls exist'
  $images = Of-Class 'LunaNativeImage'
  if ($images.Count -ne 5) { throw "expected 5 native image windows, found $($images.Count)" }
  $combo = Of-Class 'ComboBox' | Select-Object -First 1
  $track = Of-Class 'msctls_trackbar32' | Select-Object -First 1
  $bars = Of-Class 'msctls_progress32'
  if (!$combo -or !$track -or $bars.Count -ne 2) { throw 'combo box, trackbar or progress bars missing' }
  if ([int][LunaW]::SendMessage($combo,0x0146,[IntPtr]::Zero,[IntPtr]::Zero) -ne 3) { throw 'the combo box does not have 3 items' } # CB_GETCOUNT
  if ([int][LunaW]::SendMessage($combo,0x0147,[IntPtr]::Zero,[IntPtr]::Zero) -ne 0) { throw 'the first option is not selected' } # CB_GETCURSEL
  if ([int][LunaW]::SendMessage($track,0x0402,[IntPtr]::Zero,[IntPtr]::Zero) -ne 20) { throw 'the trackbar range is not 0..20 (100 / step 5)' } # TBM_GETRANGEMAX
  if ([int][LunaW]::SendMessage($track,0x0400,[IntPtr]::Zero,[IntPtr]::Zero) -ne 8) { throw 'the trackbar is not at 40 (position 8)' } # TBM_GETPOS
  $barTop = $bars | Sort-Object { [LunaW]::Top($_) } | Select-Object -First 1
  if ([int][LunaW]::SendMessage($barTop,0x0408,[IntPtr]::Zero,[IntPtr]::Zero) -ne 4000) { throw 'the progress bar is not at 0.4' } # PBM_GETPOS
  Write-Output 'ok: combo box (3 options), trackbar (0..20 at 8), progress bar (0.4)'
  [void][LunaW]::MoveWindow($window,100,60,560,800,$true)
  Start-Sleep -Milliseconds 400

  Write-Output '== pixels: what GDI+ really painted (PrintWindow)'
  $byTop = $images | Sort-Object { [LunaW]::CenterX($_) }
  foreach ($im in $byTop) { Write-Output ("image {0}: {1}x{2} client, centre x {3}, top {4}" -f $im, [LunaW]::ClientWidth($im), [LunaW]::ClientHeight($im), [LunaW]::CenterX($im), [LunaW]::Top($im)) }
  $png = $byTop[0]; $jpeg = $byTop[1]
  # the square ones are the jpeg (64), the raw RGBA (48) and the corrupt one (32)
  $squares = $byTop | Where-Object { [LunaW]::ClientWidth($_) -eq [LunaW]::ClientHeight($_) } | Sort-Object { -[LunaW]::ClientWidth($_) }
  $rgba = $squares[1]; $bad = $squares[2]
  foreach ($fy in 0.03,0.5,0.97) { Write-Output ("rgba row {0}: {1}" -f $fy, ((0.03,0.5,0.97 | ForEach-Object { [LunaW]::Pixel($rgba, [int]([LunaW]::ClientWidth($rgba) * $_), [int]([LunaW]::ClientHeight($rgba) * $fy)) }) -join ' ')) }
  function Pixel-Is([string]$What, [IntPtr]$h, [double]$fx, [double]$fy, [string]$want, [int]$tol) {
    $w = [LunaW]::ClientWidth($h); $ht = [LunaW]::ClientHeight($h)
    $got = [LunaW]::Pixel($h, [int]($w * $fx), [int]($ht * $fy))
    $ok = ($got.Length -eq 6)
    if ($ok) { for ($i = 0; $i -lt 3; $i++) { if ([Math]::Abs([Convert]::ToInt32($got.Substring($i*2,2),16) - [Convert]::ToInt32($want.Substring($i*2,2),16)) -gt $tol) { $ok = $false } } }
    if (-not $ok) { throw "${What}: pixel at ($fx,$fy) is $got, wanted $want +-$tol" }
    Write-Output "ok: $What ($got)"
  }
  Pixel-Is 'png left half is red' $png 0.125 0.5 'ff0000' 8
  Pixel-Is 'png right half is blue' $png 0.875 0.5 '0000ff' 8
  Pixel-Is 'jpeg (cover) left half is green' $jpeg 0.25 0.5 '00a000' 30
  Pixel-Is 'jpeg (cover) right half is orange' $jpeg 0.75 0.5 'ffc800' 30
  Pixel-Is 'rgba (fill) top-left is red' $rgba 0.03 0.03 'ff0000' 60
  Pixel-Is 'rgba (fill) top-right is green' $rgba 0.97 0.03 '00ff00' 60
  Pixel-Is 'rgba (fill) bottom-left is blue' $rgba 0.03 0.97 '0000ff' 60
  Pixel-Is 'corrupt image paints nothing (the surface shows)' $bad 0.5 0.5 $surface 4

  Write-Output '== image fit changes only the fit'
  $pixels = Count-Log 'luna: patch set-image id=8 '
  Click (Find-Button 'Fit: cover')
  Expect-Log 'luna: event pressed id=13'
  Expect-Log 'luna: patch set-image-fit id=8 fit=contain'
  if ((Count-Log 'luna: patch set-image id=8 ') -ne $pixels) { throw 'the pixels were sent again for a fit change' }
  Start-Sleep -Milliseconds 300
  Pixel-Is 'jpeg (contain) has a letterbox band on top' $jpeg 0.5 0.1 $surface 6
  Pixel-Is 'jpeg (contain) keeps the picture in the middle' $jpeg 0.25 0.5 '00a000' 30

  Write-Output '== select: the combo box reports the user choice'
  [void][LunaW]::SendMessage($combo,0x014E,[IntPtr]1,[IntPtr]::Zero) # CB_SETCURSEL 1, as the user's pick leaves it
  [void][LunaW]::SendMessage($window,0x0111,(Make-Long 0 1),$combo) # WM_COMMAND CBN_SELCHANGE from the combo
  Expect-Log 'luna: event option-selected id=16 index=1'
  Expect-Log 'luna: patch set-text id=17 text="Theme: Dark"'
  if ((Count-Log 'luna: patch set-selected id=16 index=1') -ne 0) { throw 'the selection was echoed back to the control' }
  Write-Output 'ok: no selection echo'

  Write-Output '== slider: the trackbar reports a snapped value, progress follows'
  [void][LunaW]::SendMessage($track,0x0405,[IntPtr]1,[IntPtr]12) # TBM_SETPOS 12 (the user's drag)
  [void][LunaW]::SendMessage($window,0x0114,(Make-Long 4 12),$track) # WM_HSCROLL TB_THUMBPOSITION from the trackbar
  Expect-Log 'luna: event value-changed id=19 value=60'
  Expect-Log 'luna: patch set-text id=20 text="Volume: 60"'
  Expect-Log 'luna: patch set-progress id=21 value=0.6 indeterminate=false'
  if ((Count-Log 'luna: patch set-value id=19 ') -ne 1) { throw 'the slider was told its own value back' }
  Write-Output 'ok: no set-value was echoed to the slider'
  Wait-Condition { [int][LunaW]::SendMessage($barTop,0x0408,[IntPtr]::Zero,[IntPtr]::Zero) -eq 6000 } 'the native progress bar did not follow'
  Write-Output 'ok: the native progress bar shows 0.6'

  Write-Output '== progress: indeterminate sweeps'
  $busyBar = $bars | Sort-Object { [LunaW]::Top($_) } | Select-Object -Last 1
  Click (Find-Button 'Busy')
  Expect-Log 'luna: event toggled id=22 checked=true'
  Expect-Log 'luna: patch set-progress id=23 value=0 indeterminate=true'
  Wait-Condition { [int][LunaW]::SendMessage($busyBar,0x0408,[IntPtr]::Zero,[IntPtr]::Zero) -gt 0 } 'the indeterminate bar does not move'
  Write-Output 'ok: the indeterminate bar sweeps'

  Write-Output '== context menu: WM_CONTEXTMENU shows a native popup menu'
  $target = Of-Class 'Static' | Where-Object { [LunaW]::Text($_) -eq 'Right-click this text' } | Select-Object -First 1
  if (!$target) { throw 'context menu target not found' }
  [void][LunaW]::SetForegroundWindow($window)
  $lp = [IntPtr](([LunaW]::CenterY($target) -shl 16) -bor ([LunaW]::CenterX($target) -band 0xFFFF))
  [void][LunaW]::PostMessage($window,0x007B,$target,$lp) # WM_CONTEXTMENU (what a right click sends)
  Start-Sleep -Milliseconds 600
  [LunaW]::Chord(@(), 0x28) # Down: the first item
  [LunaW]::Chord(@(), 0x0D) # Return
  Wait-Condition { (Count-Log 'luna: event menu-selected id=25') -ge 1 } 'the context menu item was not chosen (is the menu in the foreground?)'
  Write-Output 'ok: luna: event menu-selected id=25'
  Expect-Log 'luna: patch set-text id=29 text="menu: copy"'

  Write-Output '== keyboard shortcuts'
  [void][LunaW]::SetForegroundWindow($window)
  Start-Sleep -Milliseconds 200
  [LunaW]::Chord(@(0x11), 0x53) # Ctrl+S
  Expect-Log 'luna: event key-pressed key="s" mods=18'
  Expect-Log 'luna: patch set-text id=30 text="Saved 1 times'
  [LunaW]::Chord(@(0x11,0x10), 0x5A) # Ctrl+Shift+Z
  Expect-Log 'luna: patch set-text id=30 text="Saved 0 times'
  [LunaW]::Chord(@(0x11,0x12), 0x53) # Ctrl+Alt+S: no shortcut
  Expect-Log 'luna: event key-pressed key="s" mods=22'
  Start-Sleep -Milliseconds 300
  if ((Count-Log 'luna: patch set-text id=30 ') -ne 2) { throw 'only the declared chords may change the counter' }
  Write-Output 'ok: exactly the declared chords activated their shortcuts'

  Write-Output '== keyed <For> reorder moves native windows'
  $row1 = [regex]::Match((Log-Text), 'luna: patch create id=(\d+) parent=36 index=0 kind=row').Groups[1].Value
  $in1 = [regex]::Match((Log-Text), "luna: patch create id=(\d+) parent=$row1 index=0 kind=input").Groups[1].Value
  if (!$row1 -or !$in1) { throw 'could not find the first list row' }
  $edits = @(Of-Class 'Edit' | Sort-Object { [LunaW]::Top($_) })
  if ($edits.Count -ne 3) { throw "expected 3 row inputs, found $($edits.Count)" }
  $first = $edits[0]
  $topBefore = [LunaW]::Top($first)
  if ([LunaW]::SendText($first,0x000C,[IntPtr]::Zero,'abc') -ne [IntPtr]1) { throw 'WM_SETTEXT failed' }
  Expect-Log "luna: event text-changed id=$in1 text=`"abc`""
  $creates = Count-Log 'kind=input'; $removes = Count-Log 'luna: patch remove'
  Click (Find-Button 'Reverse')
  Expect-Log 'luna: patch move id='
  Expect-Log 'luna: patch set-text id=34 text="Order: gamma,beta,alpha"'
  if ((Count-Log 'kind=input') -ne $creates) { throw 'a row input was created again by the reorder' }
  if ((Count-Log 'luna: patch remove') -ne $removes) { throw 'a row was removed by the reorder' }
  Write-Output 'ok: the reorder created and removed nothing'
  Wait-Condition { [LunaW]::Top($first) -gt $topBefore } 'the moved native window was not re-placed'
  if (-not [LunaW]::IsWindow($first) -or [LunaW]::EditText($first) -ne 'abc') { throw 'the moved native edit lost its window or its text' }
  Write-Output 'ok: the same native EDIT (HWND) moved down and still shows "abc"'
  Click (Find-Button 'Rotate')
  Expect-Log 'luna: patch set-text id=34 text="Order: beta,alpha,gamma"'
  if ((Count-Log 'kind=input') -ne $creates) { throw 'a row input was created again by the rotation' }

  Write-Output '== every static widget was created exactly once'
  foreach ($id in 7,8,9,10,11,16,19,21,23,24) {
    if ((Count-Log "luna: patch create id=$id ") -ne 1) { throw "element id=$id was created more than once" }
  }
  Write-Output 'ok: the skeleton was built once'

  Write-Output '== clean close'
  [void][LunaW]::PostMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # WM_CLOSE
  if (-not $proc.WaitForExit(5000)) { throw 'Close did not stop the process' }
  if ($proc.ExitCode -ne 0) { throw "Nonzero exit: $($proc.ExitCode)" }
  Expect-Log 'luna: close'
  Write-Output 'Windows widgets gallery end-to-end passed'
} finally {
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
  Remove-Item -Force -ErrorAction SilentlyContinue $log, $err
}
