param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaTextTest {
  public delegate bool EnumProc(IntPtr h, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr state);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder b, int max);
  [DllImport("user32.dll", EntryPoint="SendMessageW", CharSet=CharSet.Unicode)] public static extern IntPtr SendText(IntPtr h, uint msg, IntPtr w, string text);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h,b,b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
}
'@
$proc = Start-Process -FilePath $Executable -PassThru
try {
  $deadline = [DateTime]::UtcNow.AddSeconds(15)
  do { Start-Sleep -Milliseconds 100; $proc.Refresh(); if ($proc.HasExited) { throw "Application exited: $($proc.ExitCode)" }; $window=$proc.MainWindowHandle } while ($window -eq [IntPtr]::Zero -and [DateTime]::UtcNow -lt $deadline)
  if ($window -eq [IntPtr]::Zero) { throw 'No window' }
  $children = [System.Collections.Generic.List[IntPtr]]::new()
  $cb = [LunaTextTest+EnumProc]{ param($h,$state) $children.Add($h); return $true }
  [void][LunaTextTest]::EnumChildWindows($window,$cb,[IntPtr]::Zero)
  $edit = $children | Where-Object { [LunaTextTest]::ClassName($_) -eq 'Edit' } | Select-Object -First 1
  $label = $children | Where-Object { [LunaTextTest]::ClassName($_) -eq 'Static' } | Select-Object -First 1
  if (!$edit -or !$label) { throw 'Controls not found' }
  $text = [string]::Concat([char]0x4f60,[char]0x597d,' ',[char]0xd83c,[char]0xdf19)
  # Cross-process SetWindowText does not send WM_SETTEXT to a control, so no EN_CHANGE would be raised.
  if ([LunaTextTest]::SendText($edit,0x000C,[IntPtr]::Zero,$text) -ne [IntPtr]1) { throw 'WM_SETTEXT failed' }
  $deadline = [DateTime]::UtcNow.AddSeconds(5)
  do { Start-Sleep -Milliseconds 50; $actual=[LunaTextTest]::Text($label) } while ($actual -ne $text -and [DateTime]::UtcNow -lt $deadline)
  if ($actual -ne $text) { throw 'Unicode edit event did not update label' }
  [void][LunaTextTest]::SendMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero)
  if (-not $proc.WaitForExit(5000) -or $proc.ExitCode -ne 0) { throw 'Close failed' }
  Write-Output 'Windows Unicode edit event passed (WM_SETTEXT simulation)'
} finally { if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force } }
