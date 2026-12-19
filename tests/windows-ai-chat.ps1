# End-to-end check of Luna AI Chat (examples/ai_chat, compiled from 7 .luna.tsx
# modules by luna-tsx) on Win32. Needs an interactive desktop session.
# Runs against the app's own loopback fixture servers (`--fixture`, no internet)
# and a temporary LUNA_DATA_DIR:
#   boot (main + Settings secondary window) -> Demo streaming Markdown ->
#   Command Palette <Modal> -> Mode <Popover> -> Save JSON persistence ->
#   2,000 variable-height messages with bounded mounted rows (<= 50) ->
#   clean close with zero whole-tree rebuilds.
param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'

Add-Type @'
using System;
using System.Collections.Generic;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaAiChat {
  public delegate bool EnumProc(IntPtr h, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr state);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h, b, b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h, b, b.Capacity); return b.ToString(); }
  public static IntPtr FindTopWindow(uint pid, string prefix) {
    IntPtr found = IntPtr.Zero;
    EnumWindows((h, _) => {
      uint p;
      GetWindowThreadProcessId(h, out p);
      if (p == pid && IsWindowVisible(h) && Text(h).StartsWith(prefix)) {
        found = h;
        return false;
      }
      return true;
    }, IntPtr.Zero);
    return found;
  }
}
'@

$work = Join-Path ([IO.Path]::GetTempPath()) ("luna-ai-chat-" + [guid]::NewGuid().ToString('N'))
$data = Join-Path $work 'data'
New-Item -ItemType Directory -Force -Path $data | Out-Null
$dataFile = Join-Path $data 'ai_chat.json'
$log = Join-Path $work 'trace.log'
$errLog = Join-Path $work 'err.log'
$script:from = 0
$proc = $null

function Log-Text {
  try {
    $fs = [IO.File]::Open($log, 'Open', 'Read', 'ReadWrite')
    try { (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Dispose() }
  } catch { '' }
}
function New-Mark { $script:from = (Log-Text).Length }
function New-Log { (Log-Text).Substring([Math]::Min($script:from, (Log-Text).Length)) }
function Wait-Condition([scriptblock]$Condition, [string]$Failure, [int]$Seconds = 20) {
  $until = [DateTime]::UtcNow.AddSeconds($Seconds)
  do { if (& $Condition) { return }; Start-Sleep -Milliseconds 50 } while ([DateTime]::UtcNow -lt $until)
  Write-Output '--- trace ---'; Write-Output (Log-Text)
  if (Test-Path $errLog) { Write-Output '--- stderr ---'; Get-Content $errLog }
  throw $Failure
}
function Count-New([string]$Needle) { ((New-Log) -split [regex]::Escape($Needle)).Count - 1 }
function Count-All([string]$Needle) { ((Log-Text) -split [regex]::Escape($Needle)).Count - 1 }
function Expect-Log([string]$Desc, [string]$Needle, [int]$Min = 1) {
  Wait-Condition { (Count-New $Needle) -ge $Min } "$Desc (trace line missing: $Needle)"
  Write-Output "ok: $Desc"
}
function Find-Button([IntPtr]$Window, [string]$Text) {
  $list = [System.Collections.Generic.List[IntPtr]]::new()
  $cb = [LunaAiChat+EnumProc]{ param($h, $state) $list.Add($h); return $true }
  [void][LunaAiChat]::EnumChildWindows($Window, $cb, [IntPtr]::Zero)
  foreach ($h in $list) {
    if ([LunaAiChat]::ClassName($h) -eq 'Button' -and [LunaAiChat]::Text($h) -eq $Text) {
      return $h
    }
  }
  return [IntPtr]::Zero
}
function Press-Button([IntPtr]$Window, [string]$Text) {
  $btn = [IntPtr]::Zero
  Wait-Condition {
    $script:foundBtn = Find-Button $Window $Text
    $script:foundBtn -ne [IntPtr]::Zero
  } "button '$Text' not found"
  $btn = $script:foundBtn
  [void][LunaAiChat]::SendMessage($btn, 0x00F5, [IntPtr]::Zero, [IntPtr]::Zero) # BM_CLICK
}

$prevData = $env:LUNA_DATA_DIR
$prevExt = $env:LUNA_DISABLE_EXTERNAL_OPEN
try {
  $env:LUNA_DATA_DIR = $data
  $env:LUNA_DISABLE_EXTERNAL_OPEN = '1'
  $proc = Start-Process -FilePath $Executable -ArgumentList '--trace', '--fixture' -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError $errLog

  Write-Output '== boot: main window + secondary Settings window + fixture servers'
  Expect-Log 'ids announced' 'luna-ids:'
  Expect-Log 'HTTP SSE fixture server ready' 'luna-fixture-http: http://127.0.0.1:'
  Expect-Log 'WebSocket fixture server ready' 'luna-fixture-ws: ws://127.0.0.1:'
  Expect-Log 'secondary Settings window opened' 'title="Settings'
  Expect-Log 'welcome Markdown rendered' 'text="Welcome to Luna AI Chat"'

  $mainWin = [IntPtr]::Zero
  Wait-Condition {
    if ($proc.HasExited) { throw "ai_chat exited early with code $($proc.ExitCode)" }
    $script:mw = [LunaAiChat]::FindTopWindow([uint32]$proc.Id, 'Luna AI Chat')
    $script:mw -ne [IntPtr]::Zero
  } 'main Luna AI Chat window did not appear'
  $mainWin = $script:mw
  Write-Output "ok: main window appeared ('$([LunaAiChat]::Text($mainWin))')"

  $settingsWin = [LunaAiChat]::FindTopWindow([uint32]$proc.Id, 'Settings')
  if ($settingsWin -eq [IntPtr]::Zero) { throw 'secondary Settings window did not appear' }
  Write-Output "ok: secondary Settings window appeared ('$([LunaAiChat]::Text($settingsWin))')"

  $idsLine = ((Log-Text) -split "`r?`n" | Where-Object { $_ -like 'luna-ids:*' } | Select-Object -First 1)
  if ($idsLine -notmatch 'chat_list=(\d+)') { throw "chat_list id not found in: $idsLine" }
  $chatInner = [int]$Matches[1] + 1

  Write-Output '== Demo streaming Markdown: dynamic growth + completion'
  New-Mark
  Press-Button $mainWin 'Demo'
  Expect-Log 'demo stream completed' 'Stream finished ('
  Expect-Log 'streamed Markdown heading mounted' 'Key v0.6.0 Capabilities'
  Start-Sleep -Milliseconds 300
  if ($proc.HasExited) { throw "process exited after Demo stream / Notify (code $($proc.ExitCode))" }
  Write-Output 'ok: process survived Demo stream and Notify'

  Write-Output '== Command Palette <Modal>: Cmd+K button opens, Close button dismisses'
  New-Mark
  Press-Button $mainWin 'Cmd+K'
  Expect-Log 'Command Palette modal opened' 'text="New AI Session"'
  New-Mark
  Press-Button $mainWin 'Close'
  Expect-Log 'Command Palette modal closed' 'patch remove id='

  Write-Output '== Mode <Popover>: opens anchored to mode button, picking preset closes'
  New-Mark
  Press-Button $mainWin 'Demo Mode'
  Expect-Log 'Mode popover opened' 'text="Transport Mode"'
  New-Mark
  Press-Button $mainWin 'gpt-4o-mini'
  Expect-Log 'Model preset selected' 'Selected model gpt-4o-mini'
  Expect-Log 'Mode popover closed' 'patch remove id='

  Write-Output '== Persistence: Save writes ai_chat.json to temp LUNA_DATA_DIR'
  New-Mark
  Press-Button $mainWin 'Save'
  Expect-Log 'saved workspace status' 'Saved workspace to'
  if (-not (Test-Path $dataFile)) { throw 'ai_chat.json was not written' }
  $savedText = Get-Content -Raw $dataFile
  if (-not $savedText.Contains('"conversations"')) { throw 'ai_chat.json missing conversations' }
  Write-Output 'ok: ai_chat.json written cleanly'

  Write-Output '== 2,000 variable-height messages benchmark: bounded mounted rows (<= 50)'
  New-Mark
  Press-Button $mainWin '2k Msgs'
  Expect-Log 'loaded 2,000 messages' '2000 msgs'
  Start-Sleep -Milliseconds 500
  $rows = @{}
  $parentNeedle = "parent=$chatInner "
  foreach ($line in ((Log-Text) -split "`r?`n")) {
    if ($line.Contains('luna: patch create ') -and $line.Contains($parentNeedle)) {
      if ($line -match 'patch create id=(\d+) ') { $rows[$Matches[1]] = $true }
    } elseif ($line.Contains('luna: patch remove ')) {
      if ($line -match 'patch remove id=(\d+)') { $rows.Remove($Matches[1]) }
    }
  }
  $liveRows = $rows.Count
  if ($liveRows -lt 1 -or $liveRows -gt 50) {
    throw "expected 1..50 live mounted rows at 2,000 messages, got $liveRows"
  }
  Write-Output "ok: $liveRows live mounted rows in chat VirtualList (out of 2,000 variable-height messages)"

  Write-Output '== Verify zero whole-tree rebuilds and clean shutdown'
  $rootCreates = Count-All 'parent=0 index=0 kind=column'
  if ($rootCreates -ne 1) { throw "main window root column created $rootCreates times (expected 1)" }
  Write-Output 'ok: main window mounted once with zero whole-tree rebuilds'

  New-Mark
  [void][LunaAiChat]::PostMessage($mainWin, 0x0010, [IntPtr]::Zero, [IntPtr]::Zero) # WM_CLOSE
  if (-not $proc.WaitForExit(15000)) { throw 'ai_chat did not exit after WM_CLOSE on main window' }
  if ($proc.ExitCode -ne 0) { throw "ai_chat exited with code $($proc.ExitCode)" }
  Expect-Log 'primary window close requested' 'luna: event close-requested window=0'
  Expect-Log 'host closed cleanly' 'luna: close'
  Write-Output 'ok: Luna AI Chat Windows E2E passed'
} finally {
  if ($proc -and -not $proc.HasExited) { $proc.Kill() }
  if ($null -eq $prevData) { Remove-Item Env:LUNA_DATA_DIR -ErrorAction SilentlyContinue } else { $env:LUNA_DATA_DIR = $prevData }
  if ($null -eq $prevExt) { Remove-Item Env:LUNA_DISABLE_EXTERNAL_OPEN -ErrorAction SilentlyContinue } else { $env:LUNA_DISABLE_EXTERNAL_OPEN = $prevExt }
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $work
}
