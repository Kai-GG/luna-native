param([Parameter(Mandatory=$true)][string]$Executable)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public static class LunaUiTest {
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int Left,Top,Right,Bottom; }
  [StructLayout(LayoutKind.Sequential)] public struct Point { public int X,Y; }
  public delegate bool EnumProc(IntPtr h, IntPtr state);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc callback, IntPtr state);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder text, int max);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassName(IntPtr h, StringBuilder text, int max);
  [DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr h, uint msg, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int ht, bool repaint);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
  [DllImport("user32.dll")] public static extern bool ScreenToClient(IntPtr h, ref Point p);
  public static string Text(IntPtr h) { var b = new StringBuilder(512); GetWindowText(h,b,b.Capacity); return b.ToString(); }
  public static string ClassName(IntPtr h) { var b = new StringBuilder(128); GetClassName(h,b,b.Capacity); return b.ToString(); }
  public static bool FramesMatch(IntPtr parent, IntPtr label, IntPtr button) {
    Rect c,l,b; if (!GetClientRect(parent,out c) || !GetWindowRect(label,out l) || !GetWindowRect(button,out b)) return false;
    var lp = new Point { X=l.Left, Y=l.Top }; var bp = new Point { X=b.Left, Y=b.Top };
    if (!ScreenToClient(parent,ref lp) || !ScreenToClient(parent,ref bp)) return false;
    int w=c.Right-c.Left, h=c.Bottom-c.Top, available=h-Math.Min(8,h), first=(available+1)/2, second=available/2;
    return lp.X==0 && lp.Y==0 && l.Right-l.Left==w && l.Bottom-l.Top==first &&
      bp.X==0 && bp.Y==first+Math.Min(8,h) && b.Right-b.Left==w && b.Bottom-b.Top==second;
  }
}
'@
function Wait-Condition([scriptblock]$Condition, [string]$Failure) {
  $until = [DateTime]::UtcNow.AddSeconds(5)
  do {
    if (& $Condition) { return }
    Start-Sleep -Milliseconds 50
  } while ([DateTime]::UtcNow -lt $until)
  throw $Failure
}
$proc = Start-Process -FilePath $Executable -PassThru
try {
  $deadline = [DateTime]::UtcNow.AddSeconds(15)
  do {
    Start-Sleep -Milliseconds 100
    $proc.Refresh()
    if ($proc.HasExited) { throw "Application exited: $($proc.ExitCode)" }
    $window = $proc.MainWindowHandle
  } while ($window -eq [IntPtr]::Zero -and [DateTime]::UtcNow -lt $deadline)
  if ($window -eq [IntPtr]::Zero) { throw 'No accessible window in this desktop session' }
  if ([LunaUiTest]::Text($window) -ne 'Luna Native') { throw 'Unexpected window title' }
  $children = [System.Collections.Generic.List[IntPtr]]::new()
  $callback = [LunaUiTest+EnumProc]{ param($h,$state) $children.Add($h); return $true }
  [void][LunaUiTest]::EnumChildWindows($window,$callback,[IntPtr]::Zero)
  $label = $children | Where-Object { [LunaUiTest]::ClassName($_) -eq 'Static' } | Select-Object -First 1
  $button = $children | Where-Object { [LunaUiTest]::ClassName($_) -eq 'Button' } | Select-Object -First 1
  if (!$label -or !$button) { throw 'Label or button not found' }
  if ([LunaUiTest]::Text($label) -ne 'Count: 0') { throw 'Incorrect initial count' }
  if (-not [LunaUiTest]::MoveWindow($window,100,100,600,400,$true)) { throw 'Resize failed' }
  Wait-Condition { [LunaUiTest]::FramesMatch($window,$label,$button) } 'Frames do not match shared layout after resize'
  [void][LunaUiTest]::SendMessage($button,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero) # BM_CLICK
  Wait-Condition { [LunaUiTest]::Text($label) -eq 'Count: 1' } 'First click did not update count'
  if (-not [LunaUiTest]::MoveWindow($window,100,100,360,240,$true)) { throw 'Shrink failed' }
  Wait-Condition { [LunaUiTest]::FramesMatch($window,$label,$button) } 'Frames do not match shared layout after shrink'
  [void][LunaUiTest]::SendMessage($button,0x00F5,[IntPtr]::Zero,[IntPtr]::Zero)
  Wait-Condition { [LunaUiTest]::Text($label) -eq 'Count: 2' } 'Second click did not update count'
  [void][LunaUiTest]::SendMessage($window,0x0010,[IntPtr]::Zero,[IntPtr]::Zero) # WM_CLOSE
  if (-not $proc.WaitForExit(5000)) { throw 'Close did not stop the process' }
  if ($proc.ExitCode -ne 0) { throw "Nonzero exit: $($proc.ExitCode)" }
  Write-Output 'Windows window, resize, button events and close passed'
} finally {
  if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }
}
