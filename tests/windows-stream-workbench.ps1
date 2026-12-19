# End-to-end check of the Luna Stream & Log Workbench (examples/stream_workbench,
# compiled from app.luna.tsx + components.luna.tsx by luna-tsx) on Win32. Needs an
# interactive desktop session. It runs against the app's own loopback fixture
# server (`--fixture`, no internet) and a temporary LUNA_DATA_DIR, drives the real
# native controls (BM_CLICK, WM_SETTEXT, SendInput for Ctrl+S and for the mouse
# clicks on the tab headers and a list row) and asserts on the `luna: ...` trace and
# on the files: boot -> Connect streams SSE events into the VirtualList (WinHTTP,
# progress, counters) -> a row click fills the Inspector -> 10,000 benchmark rows keep
# a constant number of mounted rows -> Tabs switch -> notes are typed and Ctrl+S writes
# the data file -> the tray checkbox sends SetTray / RemoveTray (Shell_NotifyIconW) and
# the test button sends Notify (a balloon, or nothing when the shell is not there: it
# must never crash) -> Stop cancels a never-ending stream -> clean close -> a second
# run restores the session.
param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaS {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int Left,Top,Right,Bottom; }
  [StructLayout(LayoutKind.Sequential)] public struct Pt { public int X,Y; }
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
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref Pt p);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll", EntryPoint="GetWindowLongW")] public static extern int GetStyle(IntPtr h, int index);
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, INPUT[] inputs, int size);
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h,b,b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
  public static int Top(IntPtr h) { Rect r; GetWindowRect(h, out r); return r.Top; }
  public static int Left(IntPtr h) { Rect r; GetWindowRect(h, out r); return r.Left; }
  public static int ClientScreenX(IntPtr h) { Pt p; p.X = 0; p.Y = 0; ClientToScreen(h, ref p); return p.X; }
  public static int ClientScreenY(IntPtr h) { Pt p; p.X = 0; p.Y = 0; ClientToScreen(h, ref p); return p.Y; }
  static uint Send(INPUT i) { return SendInput(1, new INPUT[] { i }, Marshal.SizeOf(typeof(INPUT))); }
  public static void Key(ushort vk, bool down) {
    var i = new INPUT { type = 1 }; i.u.ki.wVk = vk; i.u.ki.dwFlags = down ? 0u : 2u; Send(i);
  }
  public static void Chord(ushort[] mods, ushort key) {
    foreach (var m in mods) { Key(m, true); System.Threading.Thread.Sleep(30); }
    Key(key, true); System.Threading.Thread.Sleep(30); Key(key, false); System.Threading.Thread.Sleep(30);
    for (int k = mods.Length - 1; k >= 0; k--) { Key(mods[k], false); System.Threading.Thread.Sleep(30); }
  }
  // a left click at a screen point (SetCursorPos, then the button down and up)
  public static void Click(int x, int y) {
    SetCursorPos(x, y); System.Threading.Thread.Sleep(120);
    var d = new INPUT { type = 0 }; d.u.mi.dwFlags = 0x0002; Send(d); System.Threading.Thread.Sleep(60);
    var u = new INPUT { type = 0 }; u.u.mi.dwFlags = 0x0004; Send(u); System.Threading.Thread.Sleep(60);
  }
}
'@
$work = Join-Path ([IO.Path]::GetTempPath()) ("luna-stream-workbench-" + [guid]::NewGuid().ToString('N'))
$data = Join-Path $work 'data'
New-Item -ItemType Directory -Force -Path $data | Out-Null
$dataFile = Join-Path $data 'stream_workbench.json'
$script:log = $null
$script:proc = $null
$script:window = [IntPtr]::Zero
$script:from = 0

# ids of the statically mounted widgets (see app.luna.tsx / app.gen.mbt)
$URL = 18; $CONNECT = 20; $STOP = 21; $PROGRESS = 23; $PROGRESS_TEXT = 24
$FILTER = 45; $LIST_COUNT = 49; $LIST = 51
$TAB_NOTES = 59; $TAB_SETTINGS = 61; $STATUS = 63

function Log-Text {
  try {
    $fs = [IO.File]::Open($script:log, 'Open', 'Read', 'ReadWrite')
    try { (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Dispose() }
  } catch { '' }
}
function New-Mark { $script:from = (Log-Text).Length }
function New-Log { (Log-Text).Substring([Math]::Min($script:from, (Log-Text).Length)) }
function Wait-Condition([scriptblock]$Condition, [string]$Failure, [int]$Seconds = 15) {
  $until = [DateTime]::UtcNow.AddSeconds($Seconds)
  do { if (& $Condition) { return }; Start-Sleep -Milliseconds 50 } while ([DateTime]::UtcNow -lt $until)
  Write-Output '--- trace ---'; Write-Output (Log-Text)
  throw $Failure
}
function Count-New([string]$Needle) { ((New-Log) -split [regex]::Escape($Needle)).Count - 1 }
function Expect-Log([string]$Needle, [int]$Min = 1) {
  Wait-Condition { (Count-New $Needle) -ge $Min } "trace line missing: $Needle"
  Write-Output "ok: $Needle"
}
function Absent-Log([string]$What, [string]$Needle) {
  if ((Count-New $Needle) -ne 0) { Write-Output (Log-Text); throw "$What" }
  Write-Output "ok: $What"
}

function Controls {
  $list = [System.Collections.Generic.List[IntPtr]]::new()
  $cb = [LunaS+EnumProc]{ param($h,$state) $list.Add($h); return $true }
  [void][LunaS]::EnumChildWindows($script:window,$cb,[IntPtr]::Zero)
  return @($list)
}
function Of-Class([string]$Class) { @(Controls | Where-Object { [LunaS]::ClassName($_) -eq $Class }) }
function Find-Button([string]$Text) { @(Of-Class 'Button' | Where-Object { [LunaS]::Text($_) -eq $Text }) | Select-Object -First 1 }
function Press([string]$Text) {
  $b = Find-Button $Text
  if (!$b) { throw "button '$Text' not found" }
  [void][LunaS]::SendMessage($b,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero) # BM_CLICK
}
function Make-Long([int]$lo, [int]$hi) { [IntPtr](($hi -shl 16) -bor ($lo -band 0xFFFF)) }
# ES_MULTILINE = 0x4, ES_PASSWORD = 0x20
function Multiline([IntPtr]$h) { ([LunaS]::GetStyle($h, -16) -band 0x4) -ne 0 }
function Password([IntPtr]$h) { ([LunaS]::GetStyle($h, -16) -band 0x20) -ne 0 }
function Sorted-Edits { @(Of-Class 'Edit' | Where-Object { -not (Multiline $_) -and -not (Password $_) } | Sort-Object { [LunaS]::Top($_) * 10000 + [LunaS]::Left($_) }) }
function Url-Edit { (Sorted-Edits)[0] }
function Notes-Edit { @(Of-Class 'Edit' | Where-Object { Multiline $_ }) | Select-Object -First 1 }
function Describe-Controls {
  Write-Output '--- controls ---'
  foreach ($c in Controls) {
    Write-Output ("{0} class={1} text='{2}' top={3} left={4} style=0x{5:x}" -f $c, [LunaS]::ClassName($c), ([LunaS]::Text($c)), [LunaS]::Top($c), [LunaS]::Left($c), [LunaS]::GetStyle($c, -16))
  }
}
function Set-Text([IntPtr]$edit, [string]$text) {
  if ([LunaS]::SendText($edit,0x000C,[IntPtr]::Zero,$text) -ne [IntPtr]1) { throw 'WM_SETTEXT failed' }
}
# A multi-line EDIT does not send EN_CHANGE for WM_SETTEXT (documented), so announce it like the control would.
function Set-Notes([string]$text) {
  $edit = Notes-Edit
  Set-Text $edit $text
  [void][LunaS]::SendMessage($script:window,0x0111,(Make-Long 0 0x0300),$edit) # WM_COMMAND EN_CHANGE
}
function Set-Url([string]$value) {
  Set-Text (Url-Edit) $value
  Expect-Log "luna: event text-changed id=$URL text=`"$value`""
}
function Chord-Ctrl-S {
  [void][LunaS]::SetForegroundWindow($script:window)
  Start-Sleep -Milliseconds 200
  [LunaS]::Chord(@(0x11), 0x53)
}

# the last frame (x y w h, logical px) the trace reports for a widget
function Frame([int]$id) {
  $m = [regex]::Matches((Log-Text), "luna: frame id=$id x=(-?\d+) y=(-?\d+) w=(\d+) h=(\d+)")
  if ($m.Count -eq 0) { throw "no frame for id $id" }
  $g = $m[$m.Count - 1].Groups
  return @([int]$g[1].Value, [int]$g[2].Value, [int]$g[3].Value, [int]$g[4].Value)
}
function Scale-Percent {
  $m = [regex]::Matches((Log-Text), 'luna: scale (\d+)')
  if ($m.Count -eq 0) { return 100 }
  return [int]$m[$m.Count - 1].Groups[1].Value
}
# a real mouse click on a point (logical client px, plus offset) of the main window
function Click-Client([int]$x, [int]$y) {
  [void][LunaS]::SetForegroundWindow($script:window)
  Start-Sleep -Milliseconds 150
  $s = (Scale-Percent) / 100.0
  $sx = [LunaS]::ClientScreenX($script:window) + [int]($x * $s)
  $sy = [LunaS]::ClientScreenY($script:window) + [int]($y * $s)
  [LunaS]::Click($sx, $sy)
}
function Click-Frame([int]$id) {
  $f = Frame $id
  Click-Client ($f[0] + [int]($f[2] / 2)) ($f[1] + [int]($f[3] / 2))
}
# a child of a scroll reports its frame relative to the scroll
function Click-In-Scroll([int]$scroll, [int]$child) {
  $s = Frame $scroll; $c = Frame $child
  Click-Client ($s[0] + $c[0] + [int]($c[2] / 2)) ($s[1] + $c[1] + [int]($c[3] / 2))
}
# the mounted rows of the list: rows created under the list's content column minus the ones removed again
function Live-Rows {
  $rows = @{}
  foreach ($line in ((Log-Text) -split "`n")) {
    if ($line -match 'luna: patch create id=(\d+) parent=52 index=\d+ kind=row') { $rows[$Matches[1]] = $true }
    elseif ($line -match 'luna: patch remove id=(\d+)') { if ($rows.ContainsKey($Matches[1])) { $rows.Remove($Matches[1]) } }
  }
  return $rows.Count
}

function Start-App([string]$suffix) {
  $script:log = Join-Path $work "trace-$suffix.log"
  $err = "$($script:log).err"
  $env:LUNA_DATA_DIR = $data
  Remove-Item Env:\LUNA_DISABLE_NOTIFY -ErrorAction SilentlyContinue # a real Notify must not crash the app
  $script:proc = Start-Process -FilePath $Executable -ArgumentList '--fixture','--trace' -PassThru -RedirectStandardOutput $script:log -RedirectStandardError $err
  $script:from = 0
  $deadline = [DateTime]::UtcNow.AddSeconds(30)
  do {
    Start-Sleep -Milliseconds 100; $script:proc.Refresh()
    if ($script:proc.HasExited) { throw "Application exited: $($script:proc.ExitCode)" }
    $script:window = $script:proc.MainWindowHandle
  } while ($script:window -eq [IntPtr]::Zero -and [DateTime]::UtcNow -lt $deadline)
  if ($script:window -eq [IntPtr]::Zero) { throw 'No window in this desktop session' }
  Wait-Condition { [LunaS]::Text($script:window).StartsWith('Stream Workbench') } 'Unexpected window title'
}
function Stop-App {
  [void][LunaS]::PostMessage($script:window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # WM_CLOSE
  if (-not $script:proc.WaitForExit(8000)) { throw 'Close did not stop the process' }
  if ($script:proc.ExitCode -ne 0) { throw "Nonzero exit: $($script:proc.ExitCode)" }
  Expect-Log 'luna: event close-requested window=0'
  Expect-Log 'luna: close'
}

try {
  Write-Output '== boot: window, fixture server, data directory, no tray yet'
  Start-App 'first'
  Expect-Log 'luna-fixture: http://127.0.0.1:'
  Expect-Log 'luna-data: '
  Expect-Log 'luna: patch set-title window=0 title="Stream Workbench - Idle"'
  Expect-Log "luna: patch set-text id=$URL text=`"fixture`""
  Expect-Log 'text="No saved session yet"'
  Expect-Log 'luna: patch remove-tray'
  Wait-Condition { [LunaS]::Text($script:window) -eq 'Stream Workbench - Idle' } 'the native window title did not follow'
  Write-Output 'ok: the native window title is reactive'

  Write-Output '== SSE: Connect streams events into the VirtualList (WinHTTP)'
  New-Mark
  Press 'Connect'
  Expect-Log 'title="Stream Workbench - Connecting'
  Expect-Log "luna: patch set-progress id=$PROGRESS value=0 indeterminate=true"
  Expect-Log 'title="Stream Workbench - Streaming'
  Expect-Log 'kind=label text="#1"'
  Expect-Log "luna: patch set-text id=$LIST_COUNT text=`"8 of 8 rows`""
  Expect-Log 'title="Stream Workbench - Done'
  Expect-Log "luna: patch set-text id=$PROGRESS_TEXT text=`"8 events"
  Absent-Log 'no error banner' 'The server answered'

  Write-Output '== selection: a row click fills the Inspector'
  New-Mark
  $m = [regex]::Matches((Log-Text), 'luna: patch create id=\d+ parent=(\d+) index=0 kind=label text="#3"')
  if ($m.Count -eq 0) { throw 'row #3 was not created' }
  $row = [int]$m[$m.Count - 1].Groups[1].Value
  Click-In-Scroll $LIST $row
  Expect-Log "luna: event clicked id=$row"
  Expect-Log 'text="#3 tick (sse)"'

  Write-Output '== 10,000 rows: a constant number of mounted rows'
  New-Mark
  Press '10,000 rows'
  Expect-Log "luna: patch set-text id=$LIST_COUNT text=`"10000 of 10000 rows`""
  Start-Sleep -Milliseconds 500
  $rows = Live-Rows
  Write-Output "mounted rows after the load: $rows"
  if ($rows -le 3 -or $rows -ge 60) { throw "$rows mounted rows for a 10,000-row virtual list" }

  Write-Output '== Tabs: Notes & Files, Settings & System'
  New-Mark
  Click-Frame $TAB_NOTES
  Expect-Log 'text="SESSION NOTES (saved in the data file)"'
  Expect-Log 'kind=textarea'
  New-Mark
  Click-Frame $TAB_SETTINGS
  Expect-Log 'text="Show the system tray icon"'
  Expect-Log 'stream_workbench.json'

  Write-Output '== notes: typing marks the session dirty, Ctrl+S writes the data file'
  Click-Frame $TAB_NOTES
  Start-Sleep -Milliseconds 500
  New-Mark
  Set-Notes 'ship it'
  Expect-Log 'text="ship it"'
  Expect-Log 'title="Stream Workbench - Done *"'
  Chord-Ctrl-S
  Expect-Log "luna: patch set-text id=$STATUS text=`"Saved to "
  Expect-Log 'title="Stream Workbench - Done"'
  if (-not (Test-Path $dataFile)) { throw 'the data file was not written' }
  $json = Get-Content -Raw $dataFile
  if (-not $json.Contains('ship it')) { throw 'the note is not in the data file' }
  if ($json.Contains('token')) { throw 'the token must never be saved' }
  if (Test-Path "$dataFile.tmp") { throw 'the temporary file was left behind' }
  Write-Output 'ok: the data file holds the note'

  Write-Output '== tray and notification (protocol v9): Shell_NotifyIconW, and Notify must never crash'
  Click-Frame $TAB_SETTINGS
  Start-Sleep -Milliseconds 500
  New-Mark
  Press 'Show the system tray icon'
  Expect-Log 'luna: patch set-tray title="Luna" tooltip="Luna Stream Workbench" icon=true items=5'
  Expect-Log 'text="Tray icon on (clicked 0 times)"'
  New-Mark
  Press 'Send test notification'
  Expect-Log 'luna: patch notify title="Luna Stream Workbench" body="Test notification: '
  Start-Sleep -Milliseconds 800
  $script:proc.Refresh()
  if ($script:proc.HasExited) { throw 'the app died on Notify' }
  Write-Output 'ok: the app survived Notify'
  New-Mark
  Press 'Show the system tray icon'
  Expect-Log 'luna: patch remove-tray'
  Expect-Log 'text="Tray icon off"'
  New-Mark
  Press 'Show the system tray icon'
  Expect-Log 'luna: patch set-tray title="Luna"'

  Write-Output '== Stop: a never-ending stream is cancelled'
  New-Mark
  Set-Url 'fixture:forever'
  Press 'Connect'
  Expect-Log 'title="Stream Workbench - Streaming'
  Expect-Log 'luna: patch set-tray title="Luna" tooltip="Luna Stream Workbench - streaming"'
  Start-Sleep -Milliseconds 500
  Press 'Stop'
  Expect-Log 'title="Stream Workbench - Stopped'
  Expect-Log "luna: patch set-text id=$STATUS text=`"Stopped the stream`""
  Absent-Log 'no error banner for a cancel' 'Network error'

  Write-Output '== errors: an unusable endpoint shows a banner that can be dismissed'
  New-Mark
  Set-Url 'ftp://example.com/feed'
  Press 'Connect'
  Expect-Log 'text="Only http and https URLs are supported."'
  New-Mark
  Press 'Dismiss'
  Expect-Log 'luna: patch remove id='

  Write-Output '== save, then close cleanly'
  New-Mark
  Set-Url 'fixture'
  Chord-Ctrl-S
  Expect-Log "luna: patch set-text id=$STATUS text=`"Saved to "
  if (-not ((Get-Content -Raw $dataFile) -match '"tray":\s*true')) { throw 'the tray preference is not saved' }
  Stop-App

  Write-Output '== restart: the data file restores the endpoint, notes and tray preference'
  Start-App 'second'
  Expect-Log 'text="Loaded the saved session"'
  Expect-Log "luna: patch set-text id=$URL text=`"fixture`""
  Expect-Log 'luna: patch set-tray title="Luna"'
  Absent-Log 'a fresh load is not dirty' 'Stream Workbench - Idle *'
  Click-Frame $TAB_NOTES
  Expect-Log 'ship it'

  Write-Output '== clean close'
  New-Mark
  Stop-App
  Write-Output 'Windows stream workbench end-to-end passed'
} catch {
  try { Describe-Controls } catch { }
  throw
} finally {
  if ($script:proc -and -not $script:proc.HasExited) { Stop-Process -Id $script:proc.Id -Force }
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $work
}
