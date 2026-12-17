# End-to-end check of the GitHub Repo Explorer (examples/repo_explorer, compiled
# from app.luna.tsx by luna-tsx) on Win32. Needs an interactive desktop session.
# It runs against the app's own loopback fixture server (`--fixture`, no
# internet) and a temporary LUNA_DATA_DIR, drives the real native controls
# (BM_CLICK, WM_SETTEXT, CB_SETCURSEL + WM_COMMAND, SendInput for Ctrl+S) and
# asserts on the `luna: ...` trace, on PrintWindow pixels and on the files:
# boot -> WinHTTP fetch of the repository, its issues and the PNG avatar decoded
# by GDI+ and painted -> combo boxes (sort, state filter) -> typed notes mark
# the window dirty -> Ctrl+S writes the data file -> a cancelled slow request, a
# 404 and a 403 rate limit show banners -> Export writes a file -> clean close
# -> a second run restores the repository, notes, bookmarks and preferences.
param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaR {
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
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsWindowEnabled(IntPtr h);
  [DllImport("user32.dll", EntryPoint="GetWindowLongW")] public static extern int GetStyle(IntPtr h, int index);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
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
  // an EDIT keeps its text in its own process: ask it with WM_GETTEXT
  public static string EditText(IntPtr h) { var b = new StringBuilder(4096); GetTextMsg(h,0x000D,(IntPtr)4096,b); return b.ToString(); }
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h,b,b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
  public static int ClientWidth(IntPtr h) { Rect r; GetClientRect(h, out r); return r.Right - r.Left; }
  public static int ClientHeight(IntPtr h) { Rect r; GetClientRect(h, out r); return r.Bottom - r.Top; }
  public static int Top(IntPtr h) { Rect r; GetWindowRect(h, out r); return r.Top; }
  public static int Left(IntPtr h) { Rect r; GetWindowRect(h, out r); return r.Left; }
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
$work = Join-Path ([IO.Path]::GetTempPath()) ("luna-repo-explorer-" + [guid]::NewGuid().ToString('N'))
$data = Join-Path $work 'data'
New-Item -ItemType Directory -Force -Path $data | Out-Null
$dataFile = Join-Path $data 'repo_explorer.json'
$script:log = $null
$script:proc = $null
$script:window = [IntPtr]::Zero
$script:from = 0

# ids of the statically mounted widgets (see app.luna.tsx)
$REPO_INPUT = 14; $CANCEL = 17; $PROGRESS = 18; $AVATAR = 23
$STATE_SELECT = 53; $SORT_SELECT = 54; $ISSUE_COUNT = 57; $NOTES = 63; $DIRTY = 68; $STATUS = 71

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
  $cb = [LunaR+EnumProc]{ param($h,$state) $list.Add($h); return $true }
  [void][LunaR]::EnumChildWindows($script:window,$cb,[IntPtr]::Zero)
  return @($list)
}
function Of-Class([string]$Class) { @(Controls | Where-Object { [LunaR]::ClassName($_) -eq $Class }) }
function Find-Button([string]$Text) { @(Of-Class 'Button' | Where-Object { [LunaR]::Text($_) -eq $Text }) | Select-Object -First 1 }
function Press([string]$Text) {
  $b = Find-Button $Text
  if (!$b) { throw "button '$Text' not found" }
  [void][LunaR]::SendMessage($b,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero) # BM_CLICK
}
function Make-Long([int]$lo, [int]$hi) { [IntPtr](($hi -shl 16) -bor ($lo -band 0xFFFF)) }
# the single-line repository box and the multi-line notes (ES_MULTILINE = 0x4)
function Multiline([IntPtr]$h) { ([LunaR]::GetStyle($h, -16) -band 0x4) -ne 0 }
function Repo-Edit { @(Of-Class 'Edit' | Where-Object { -not (Multiline $_) }) | Select-Object -First 1 }
function Notes-Edit { @(Of-Class 'Edit' | Where-Object { Multiline $_ }) | Select-Object -First 1 }
function Describe-Controls {
  Write-Output '--- controls ---'
  foreach ($c in Controls) {
    Write-Output ("{0} class={1} text='{2}' top={3} left={4} enabled={5} visible={6} style=0x{7:x}" -f $c, [LunaR]::ClassName($c), ([LunaR]::Text($c)), [LunaR]::Top($c), [LunaR]::Left($c), [LunaR]::IsWindowEnabled($c), [LunaR]::IsWindowVisible($c), [LunaR]::GetStyle($c, -16))
  }
}
function Combos { @(Of-Class 'ComboBox' | Sort-Object { [LunaR]::Top($_) * 10000 + [LunaR]::Left($_) }) }
function Set-Text([IntPtr]$edit, [string]$text) {
  if ([LunaR]::SendText($edit,0x000C,[IntPtr]::Zero,$text) -ne [IntPtr]1) { throw 'WM_SETTEXT failed' }
}
# A multi-line EDIT does not send EN_CHANGE for WM_SETTEXT (documented), so
# announce the change to the parent the way the control would for typing.
function Set-Notes([string]$text) {
  $edit = Notes-Edit
  Set-Text $edit $text
  [void][LunaR]::SendMessage($script:window,0x0111,(Make-Long 0 0x0300),$edit) # WM_COMMAND EN_CHANGE
}
function Set-Repo([string]$name) {
  Set-Text (Repo-Edit) $name
  Expect-Log "luna: event text-changed id=$REPO_INPUT text=`"$name`""
}
function Choose([int]$comboIndex, [int]$item) {
  $combo = (Combos)[$comboIndex]
  [void][LunaR]::SendMessage($combo,0x014E,[IntPtr]$item,[IntPtr]::Zero) # CB_SETCURSEL
  [void][LunaR]::SendMessage($script:window,0x0111,(Make-Long 0 1),$combo) # WM_COMMAND CBN_SELCHANGE
}
function Pixel-Is([string]$What, [IntPtr]$h, [double]$fx, [double]$fy, [string]$want, [int]$tol) {
  $w = [LunaR]::ClientWidth($h); $ht = [LunaR]::ClientHeight($h)
  $got = [LunaR]::Pixel($h, [int]($w * $fx), [int]($ht * $fy))
  $ok = ($got.Length -eq 6)
  if ($ok) { for ($i = 0; $i -lt 3; $i++) { if ([Math]::Abs([Convert]::ToInt32($got.Substring($i*2,2),16) - [Convert]::ToInt32($want.Substring($i*2,2),16)) -gt $tol) { $ok = $false } } }
  if (-not $ok) { throw "${What}: pixel at ($fx,$fy) is $got, wanted $want +-$tol" }
  Write-Output "ok: $What ($got)"
}
function Chord-Ctrl-S {
  [void][LunaR]::SetForegroundWindow($script:window)
  Start-Sleep -Milliseconds 200
  [LunaR]::Chord(@(0x11), 0x53)
}

function Start-App([string]$suffix) {
  $script:log = Join-Path $work "trace-$suffix.log"
  $err = "$($script:log).err"
  $env:LUNA_DATA_DIR = $data
  $script:proc = Start-Process -FilePath $Executable -ArgumentList '--fixture','--trace' -PassThru -RedirectStandardOutput $script:log -RedirectStandardError $err
  $script:from = 0
  $deadline = [DateTime]::UtcNow.AddSeconds(30)
  do {
    Start-Sleep -Milliseconds 100; $script:proc.Refresh()
    if ($script:proc.HasExited) { throw "Application exited: $($script:proc.ExitCode)" }
    $script:window = $script:proc.MainWindowHandle
  } while ($script:window -eq [IntPtr]::Zero -and [DateTime]::UtcNow -lt $deadline)
  if ($script:window -eq [IntPtr]::Zero) { throw 'No window in this desktop session' }
  Wait-Condition { [LunaR]::Text($script:window).StartsWith('Repo Explorer') } 'Unexpected window title'
}
function Stop-App {
  [void][LunaR]::PostMessage($script:window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # WM_CLOSE
  if (-not $script:proc.WaitForExit(8000)) { throw 'Close did not stop the process' }
  if ($script:proc.ExitCode -ne 0) { throw "Nonzero exit: $($script:proc.ExitCode)" }
  Expect-Log 'luna: event close-requested window=0'
  Expect-Log 'luna: close'
}

try {
  Write-Output '== boot: window, fixture server, data directory'
  Start-App 'first'
  Expect-Log 'luna-fixture: http://127.0.0.1:'
  Expect-Log 'luna-data: '
  Expect-Log 'text="No saved data yet"'
  Expect-Log 'luna: patch set-title window=0 title="Repo Explorer - Kai-GG/luna-native"'
  Wait-Condition { [LunaR]::Text($script:window) -eq 'Repo Explorer - Kai-GG/luna-native' } 'the native window title did not follow'
  Write-Output 'ok: the native window title is reactive'

  Write-Output '== HTTP: repository, issues and the PNG avatar arrive without blocking the UI'
  Expect-Log "luna: patch set-progress id=$PROGRESS value=0 indeterminate=true"
  Expect-Log 'text="A fixture repository for Kai-GG/luna-native"'
  Expect-Log 'text="1.2k"'
  Expect-Log 'text="#14 Crash when resizing the window by ada"'
  Expect-Log ' opacity=1 padding=4' # status badges: the leaf text padding reached the host (inset text in the pill)
  Expect-Log "luna: patch set-text id=$ISSUE_COUNT text=`"4 of 4 issues`""
  Expect-Log "luna: patch set-image id=$AVATAR source=encoded format=png bytes=79"
  Expect-Log "luna: event image-decoded id=$AVATAR size=16x8"
  Expect-Log "luna: patch set-progress id=$PROGRESS value=0 indeterminate=false"
  Expect-Log 'text="Ready"'
  Absent-Log 'no banner on success' 'Network error'

  Write-Output '== pixels: the avatar is really painted (left red, right blue)'
  Start-Sleep -Milliseconds 600
  $avatar = Of-Class 'LunaNativeImage' | Select-Object -First 1
  if (!$avatar) { throw 'the native image window is missing' }
  Pixel-Is 'avatar left half is red' $avatar 0.12 0.5 'ff0000' 10
  Pixel-Is 'avatar right half is blue' $avatar 0.88 0.5 '0000ff' 10

  Write-Output '== sort: choosing "Title A-Z" moves the rows in place'
  if ((Combos).Count -ne 3) { throw "expected 3 combo boxes, found $((Combos).Count)" }
  New-Mark
  Choose 2 2
  Expect-Log "luna: event option-selected id=$SORT_SELECT index=2"
  Expect-Log 'luna: patch move id='
  Absent-Log 'nothing was created by the reorder' 'kind=row'
  Absent-Log 'nothing was removed by the reorder' 'luna: patch remove'
  Expect-Log 'title="Repo Explorer - Kai-GG/luna-native *"'
  Expect-Log "luna: patch set-text id=$DIRTY text=`"Unsaved changes`""
  Wait-Condition { [LunaR]::Text($script:window) -eq 'Repo Explorer - Kai-GG/luna-native *' } 'the native window title did not show the dirty mark'

  Write-Output '== state filter: "closed" fetches again with the new query'
  New-Mark
  Choose 1 1
  Expect-Log "luna: event option-selected id=$STATE_SELECT index=1"
  Expect-Log 'text="#11 Fix a typo in the README by grace"'
  Expect-Log "luna: patch set-text id=$ISSUE_COUNT text=`"3 of 3 issues`""

  Write-Output '== notes: typing marks the window dirty, Ctrl+S writes the data file'
  New-Mark
  Set-Notes 'ship it'
  Expect-Log "luna: event text-changed id=$NOTES text=`"ship it`""
  Chord-Ctrl-S
  Expect-Log "luna: patch set-text id=$STATUS text=`"Saved to "
  Expect-Log "luna: patch set-text id=$DIRTY text=`"All changes saved`""
  if (-not (Test-Path $dataFile)) { throw 'the data file was not written' }
  $json = Get-Content -Raw $dataFile
  if (-not $json.Contains('ship it')) { throw 'the note is not in the data file' }
  if (-not $json.Contains('Kai-GG/luna-native')) { throw 'the repository is not in the data file' }
  if (Test-Path "$dataFile.tmp") { throw 'the temporary file was left behind' }
  Write-Output 'ok: the data file holds the note and the last repository'

  Write-Output '== bookmark'
  New-Mark
  Press 'Bookmark'
  Expect-Log 'text="1. Kai-GG/luna-native"'
  Expect-Log 'text="Bookmarked"'

  Write-Output '== cancel: a slow request is aborted and the UI stays responsive'
  New-Mark
  Set-Repo 'slow/repo'
  Press 'Refresh'
  Expect-Log "luna: patch set-progress id=$PROGRESS value=0 indeterminate=true"
  Expect-Log "luna: patch set-enabled id=$CANCEL enabled=true"
  Start-Sleep -Milliseconds 500
  Press 'Cancel'
  Expect-Log "luna: patch set-text id=$STATUS text=`"Cancelled the request`""
  Expect-Log "luna: patch set-progress id=$PROGRESS value=0 indeterminate=false"
  Absent-Log 'no error banner for a cancel' 'Network error'

  Write-Output '== errors: 404 and a 403 rate limit show banners'
  New-Mark
  Set-Repo 'missing/repo'
  Press 'Refresh'
  Expect-Log 'text="Repository not found (HTTP 404)'
  New-Mark
  Set-Repo 'limited/repo'
  Press 'Refresh'
  Expect-Log 'text="GitHub API rate limit reached'

  Write-Output '== recover: a good repository clears the banner'
  New-Mark
  Set-Repo 'moonbitlang/core'
  Press 'Refresh'
  Expect-Log 'text="A fixture repository for moonbitlang/core"'
  Expect-Log 'luna: patch remove id='

  Write-Output '== export: writes a notes file'
  New-Mark
  Set-Notes 'core notes'
  Expect-Log "luna: event text-changed id=$NOTES text=`"core notes`""
  Press 'Export notes'
  Expect-Log "luna: patch set-text id=$STATUS text=`"Exported to "
  $exports = @(Get-ChildItem -Path (Join-Path $data 'exports') -File -ErrorAction SilentlyContinue)
  if ($exports.Count -lt 1) { throw 'no export file' }
  if (-not ((Get-Content -Raw $exports[0].FullName).Contains('core notes'))) { throw 'the export does not hold the note' }
  Write-Output 'ok: the export holds the note'

  Write-Output '== save, then close cleanly'
  New-Mark
  Press 'Save'
  Expect-Log "luna: patch set-text id=$STATUS text=`"Saved to "
  if (-not ((Get-Content -Raw $dataFile).Contains('core notes'))) { throw 'the second note is not saved' }
  Stop-App

  Write-Output '== restart: the data file restores repository, notes, bookmarks and preferences'
  Start-App 'second'
  Expect-Log 'luna: patch set-title window=0 title="Repo Explorer - moonbitlang/core"'
  Expect-Log 'text="Loaded '
  Expect-Log 'text="A fixture repository for moonbitlang/core"'
  Expect-Log 'text="1. Kai-GG/luna-native"'
  Expect-Log 'core notes'
  Expect-Log "luna: patch set-selected id=$SORT_SELECT index=2"
  Expect-Log "luna: patch set-selected id=$STATE_SELECT index=1"
  Absent-Log 'a fresh load is not dirty' 'Unsaved changes'

  Write-Output '== reload: an edit of the file on disk is picked up without a restart'
  [IO.File]::WriteAllText($dataFile, ((Get-Content -Raw $dataFile) -replace 'core notes','edited outside'))
  New-Mark
  Press 'Reload'
  Expect-Log 'edited outside'

  Write-Output '== clean close'
  New-Mark
  Stop-App
  Write-Output 'Windows repo explorer end-to-end passed'
} catch {
  try { Describe-Controls } catch { }
  throw
} finally {
  if ($script:proc -and -not $script:proc.HasExited) { Stop-Process -Id $script:proc.Id -Force }
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $work
}
