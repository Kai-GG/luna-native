# Win32 backend hardening (tests/windows_hardening): the shim driven directly with the
# calls that used to crash or fall back to estimates, then (with --hold) the real
# native controls inspected with PrintWindow. Needs an interactive desktop session.
#  1. runs to completion: secondary window with context-menu EDITs closed over and
#     over, native measurement of select / progress / slider, a >24 level tree
#     created, moved and removed;
#     then protocol v8: interactive cards / labels (pointer messages delivered through the
#     message loop's pump_message), <Input> placeholder / password / Enter, WM_DROPFILES and the OpenExternal
#     safety rules; then protocol v9: the notification-area icon (title, tooltip, icon, popup menu choice ->
#     MenuSelected, click -> TrayActivated, update, remove) and Notify (a balloon, or nothing without a shell);
#  2. --hold: an unstyled label inside a coloured card must paint the card colour
#     (not the white window colour), and a styled input inside it must keep its own
#     surface (not the card colour); a padded green <Text> pill has its text box inset
#     by the padding and the padding ring painted in the pill colour.
param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaHard {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int Left,Top,Right,Bottom; }
  public delegate bool EnumProc(IntPtr h, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr state);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", EntryPoint="SendMessageW", CharSet=CharSet.Unicode)] public static extern IntPtr GetTextMsg(IntPtr h, uint msg, IntPtr w, StringBuilder text);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
  [StructLayout(LayoutKind.Sequential)] public struct Pt { public int X,Y; }
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref Pt p);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern IntPtr GetDC(IntPtr h);
  [DllImport("user32.dll")] public static extern int ReleaseDC(IntPtr h, IntPtr hdc);
  [DllImport("gdi32.dll")] public static extern IntPtr CreateCompatibleDC(IntPtr hdc);
  [DllImport("gdi32.dll")] public static extern IntPtr CreateCompatibleBitmap(IntPtr hdc, int w, int h);
  [DllImport("gdi32.dll")] public static extern IntPtr SelectObject(IntPtr hdc, IntPtr obj);
  [DllImport("gdi32.dll")] public static extern uint GetPixel(IntPtr hdc, int x, int y);
  [DllImport("gdi32.dll")] public static extern bool DeleteDC(IntPtr hdc);
  [DllImport("gdi32.dll")] public static extern bool DeleteObject(IntPtr obj);
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h,b,b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
  public static string EditText(IntPtr h) { var b = new StringBuilder(512); GetTextMsg(h,0x000D,(IntPtr)512,b); return b.ToString(); }
  public static int ClientWidth(IntPtr h) { Rect r; GetClientRect(h, out r); return r.Right - r.Left; }
  public static int ClientHeight(IntPtr h) { Rect r; GetClientRect(h, out r); return r.Bottom - r.Top; }
  // rrggbb of the pixel (dx,dy) inside `child`, read from a rendering of the whole top-level window
  // (PrintWindow of a lone child control does not render it reliably)
  public static string ChildPixel(IntPtr window, IntPtr child, int dx, int dy) {
    Rect cr; GetWindowRect(child, out cr);
    Pt o; o.X = 0; o.Y = 0; ClientToScreen(window, ref o);
    return Pixel(window, cr.Left - o.X + dx, cr.Top - o.Y + dy, 3u);
  }
  public static int WindowLeft(IntPtr child, IntPtr window) {
    Rect cr; GetWindowRect(child, out cr); Pt o; o.X = 0; o.Y = 0; ClientToScreen(window, ref o); return cr.Left - o.X;
  }
  public static int WindowTop(IntPtr child, IntPtr window) {
    Rect cr; GetWindowRect(child, out cr); Pt o; o.X = 0; o.Y = 0; ClientToScreen(window, ref o); return cr.Top - o.Y;
  }
  // rrggbb of a client pixel of a window, rendered with PrintWindow into a memory DC
  public static string Pixel(IntPtr h, int x, int y) { return Pixel(h, x, y, 1u); }
  public static string Pixel(IntPtr h, int x, int y, uint flags) {
    Rect r; GetClientRect(h, out r);
    IntPtr screen = GetDC(IntPtr.Zero);
    IntPtr mem = CreateCompatibleDC(screen);
    IntPtr bmp = CreateCompatibleBitmap(screen, r.Right, r.Bottom);
    IntPtr old = SelectObject(mem, bmp);
    PrintWindow(h, mem, flags);
    uint c = GetPixel(mem, x, y);
    SelectObject(mem, old); DeleteObject(bmp); DeleteDC(mem); ReleaseDC(IntPtr.Zero, screen);
    if (c == 0xFFFFFFFF) return "outside";
    return String.Format("{0:x2}{1:x2}{2:x2}", c & 0xFF, (c >> 8) & 0xFF, (c >> 16) & 0xFF);
  }
}
'@
function Run-Tool([string[]]$ToolArgs, [string]$Log) {
  $p = if ($ToolArgs.Count -gt 0) {
    Start-Process -FilePath $Executable -ArgumentList $ToolArgs -PassThru -RedirectStandardOutput $Log -RedirectStandardError "$Log.err"
  } else {
    Start-Process -FilePath $Executable -PassThru -RedirectStandardOutput $Log -RedirectStandardError "$Log.err"
  }
  return $p
}
function Log-Text([string]$Log) {
  try {
    $fs = [IO.File]::Open($Log, 'Open', 'Read', 'ReadWrite')
    try { (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Dispose() }
  } catch { '' }
}
$base = Join-Path ([IO.Path]::GetTempPath()) ("luna-hardening-" + [guid]::NewGuid().ToString('N'))

Write-Output '== lifecycle, native measurement, deep tree'
$log1 = "$base.1.log"
$p = Run-Tool @() $log1
if (-not $p.WaitForExit(120000)) { $p.Kill(); Write-Output (Log-Text $log1); throw 'windows_hardening timed out' }
$out = Log-Text $log1
Write-Output $out
Write-Output (Log-Text "$log1.err")
if ($p.ExitCode -ne 0) { throw "windows_hardening exited with status $($p.ExitCode)" }
foreach ($line in @(
  'luna-hardening: scroll border, button opacity and cursor styles ok',
  'luna-hardening: secondary window with context menus closes ok',
  'luna-hardening: native measurement of select/progress/slider ok',
  'luna-hardening: deep tree create/move/remove ok',
  'luna-hardening: interactive containers, labels and hit testing ok',
  'luna-hardening: input placeholder, password and Submitted ok',
  'luna-hardening: file drop ok',
  'luna-hardening: OpenExternal safety ok',
  'luna-hardening: tray and notifications ok',
  'luna-hardening: focus and navigation keys ok',
  'luna-hardening: overlay click blocking ok',
  'luna-hardening: window commands ok',
  'luna-hardening: timers ok',
  'luna-hardening: passed')) {
  if (-not $out.Contains($line)) { throw "missing '$line'" }
}

Write-Output '== inherited surfaces (PrintWindow)'
$log2 = "$base.2.log"
$proc = Run-Tool @('--hold') $log2
try {
  $deadline = [DateTime]::UtcNow.AddSeconds(30)
  while (-not (Log-Text $log2).Contains('luna-hardening: holding')) {
    Start-Sleep -Milliseconds 100; $proc.Refresh()
    if ($proc.HasExited) { Write-Output (Log-Text $log2); throw "windows_hardening --hold exited: $($proc.ExitCode)" }
    if ([DateTime]::UtcNow -gt $deadline) { throw 'windows_hardening --hold never reached the hold state' }
  }
  $window = $proc.MainWindowHandle
  if ($window -eq [IntPtr]::Zero) { throw 'No window in this desktop session' }
  Start-Sleep -Milliseconds 400 # let the first paint finish
  $kids = [System.Collections.Generic.List[IntPtr]]::new()
  $cb = [LunaHard+EnumProc]{ param($h,$state) $kids.Add($h); return $true }
  [void][LunaHard]::EnumChildWindows($window,$cb,[IntPtr]::Zero)
  $label = $kids | Where-Object { ([LunaHard]::ClassName($_) -eq 'Static') -and ([LunaHard]::Text($_) -eq 'On card   ') } | Select-Object -First 1
  $edit = $kids | Where-Object { ([LunaHard]::ClassName($_) -eq 'Edit') -and ([LunaHard]::EditText($_) -eq 'hi') } | Select-Object -First 1
  if (-not $label -or -not $edit) { throw 'The label or the input of the card was not found' }
  # a padded <Text> (padding 12, green): the label's window is inset by the padding and the host paints the ring around it
  $pill = $kids | Where-Object { ([LunaHard]::ClassName($_) -eq 'Static') -and ([LunaHard]::Text($_) -eq 'PILL') } | Select-Object -First 1
  if (-not $pill) { throw 'The padded pill label was not found' }
  $pl = [LunaHard]::WindowLeft($pill,$window); $pt = [LunaHard]::WindowTop($pill,$window)
  Write-Output ("pill text box at {0},{1} size {2}x{3}" -f $pl, $pt, [LunaHard]::ClientWidth($pill), [LunaHard]::ClientHeight($pill))
  if ($pl -lt 12 -or $pt -lt 12) { throw "The padded text sits at ${pl},${pt} (it is not inset by the 12px padding)" }
  $ringLeft = [LunaHard]::ChildPixel($window, $pill, -6, 2)
  $ringTop = [LunaHard]::ChildPixel($window, $pill, 2, -6)
  $inside = [LunaHard]::ChildPixel($window, $pill, 1, 1)
  Write-Output "pill padding ring (left/top): $ringLeft / $ringTop, text box surface: $inside"
  if ($ringLeft -ne '00ff00' -or $ringTop -ne '00ff00' -or $inside -ne '00ff00') { throw 'The padding ring or the text box of the pill is not the pill background' }
  $card = '203040'
  # the right edge of the label holds trailing spaces: only its surface is painted there
  Write-Output ("label at {0},{1} size {2}x{3}; input at {4},{5}" -f [LunaHard]::WindowLeft($label,$window), [LunaHard]::WindowTop($label,$window), [LunaHard]::ClientWidth($label), [LunaHard]::ClientHeight($label), [LunaHard]::WindowLeft($edit,$window), [LunaHard]::WindowTop($edit,$window))
  Write-Output ("card surface left of the label: " + [LunaHard]::ChildPixel($window, $label, -6, 1) + ", window corner: " + [LunaHard]::Pixel($window, 1, 1, 3u))
  $lp = [LunaHard]::ChildPixel($window, $label, [LunaHard]::ClientWidth($label) - 2, 1)
  Write-Output "label surface: $lp (card $card)"
  if ($lp -ne $card) { throw "An unstyled label inside a coloured card painted $lp instead of the card colour $card" }
  $ep = [LunaHard]::ChildPixel($window, $edit, 3, 3)
  Write-Output "styled input surface: $ep"
  if ($ep -eq $card) { throw 'A styled input inherited the background of its container' }
  [void][LunaHard]::SendMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero)
  if (-not $proc.WaitForExit(10000) -or $proc.ExitCode -ne 0) { throw 'Close failed' }
  Write-Output 'Windows backend hardening passed'
} finally {
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
}
