# The `luna` developer CLI on Windows (tests/luna-cli.sh is the Linux/macOS
# counterpart): `luna new` scaffolds projects that pass `luna-tsx --check` and
# `moon check` / `moon test` against this checkout (a moon.work workspace, so
# nothing is downloaded); `luna dev --no-run` watches the TSX files, regenerates
# and rebuilds when an imported file changes and reports errors as file:line:col;
# `luna bundle` packages a release build into a zip. No display is needed.
#   moon build cmd/luna cmd/luna-tsx --target native
#   ./tests/luna-cli.ps1 -Luna <luna.exe> -LunaTsx <luna-tsx.exe> -Repo <checkout>
param(
  [Parameter(Mandatory=$true)][string]$Luna,
  [Parameter(Mandatory=$true)][string]$LunaTsx,
  [Parameter(Mandatory=$true)][string]$Repo
)
# native tools write progress to stderr: judge them by their exit code only
$ErrorActionPreference = 'Continue'
$Luna = (Resolve-Path $Luna).Path
$LunaTsx = (Resolve-Path $LunaTsx).Path
$Repo = (Resolve-Path $Repo).Path
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('luna-cli-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null

function Invoke-Tool([string]$Exe, [string[]]$ToolArgs, [string]$Cwd = '') {
  if ($Cwd -ne '') { Push-Location $Cwd }
  try {
    $out = (& $Exe @ToolArgs 2>&1 | Out-String)
    $code = $LASTEXITCODE
  } finally {
    if ($Cwd -ne '') { Pop-Location }
  }
  [pscustomobject]@{ Code = $code; Out = $out }
}
function Expect([string]$Desc, $R, [int]$Code = 0) {
  if ($R.Code -ne $Code) {
    Write-Output $R.Out
    throw "FAILED: $Desc (exit $($R.Code), wanted $Code)"
  }
  Write-Output "ok: $Desc"
}
function Has($R, [string]$Needle, [string]$Desc) {
  if (-not $R.Out.Contains($Needle)) {
    Write-Output $R.Out
    throw "FAILED: $Desc (no '$Needle' in the output)"
  }
}
function Must([bool]$Cond, [string]$Desc) {
  if (-not $Cond) { throw "FAILED: $Desc" }
  Write-Output "ok: $Desc"
}

try {
  # ---- usage and exit codes
  $r = Invoke-Tool $Luna @('--version')
  Expect 'luna --version' $r
  Must ($r.Out.StartsWith('luna ')) 'the version line'
  Expect 'an unknown command is a usage error' (Invoke-Tool $Luna @('frobnicate')) 2
  Expect 'a bad project name is a usage error' (Invoke-Tool $Luna @('new', 'bad name', '--dir', $tmp)) 2

  # ---- luna new: the basic template
  Expect 'luna new basic' (Invoke-Tool $Luna @('new', 'demo', '--dir', $tmp, '--luna-path', $Repo))
  $proj = Join-Path $tmp 'demo'
  foreach ($f in @('moon.mod', 'moon.work', 'luna.json', 'app/app.luna.tsx', 'app/components.luna.tsx', 'app/app.gen.mbt', 'cmd/main_windows/main.mbt')) {
    Must (Test-Path (Join-Path $proj $f)) "luna new created $f"
  }
  $r = Invoke-Tool $Luna @('new', 'demo', '--dir', $tmp, '--luna-path', $Repo)
  Expect 'luna new refuses a non-empty directory' $r 2
  Expect 'luna-tsx --check accepts the generated file' (Invoke-Tool $LunaTsx @('--check', 'app/app.luna.tsx') $proj)
  $r = Invoke-Tool $Luna @('check') $proj
  Expect 'luna check (luna-tsx --check + moon check)' $r
  Has $r 'luna check: ok' 'luna check reports ok'
  $r = Invoke-Tool 'moon' @('test', 'app', '--target', 'native') $proj
  Expect 'moon test app (headless MemoryHost test of the template)' $r
  Has $r 'failed: 0' 'the template test passes'

  # a stale generated file fails the check
  $gen = Join-Path $proj 'app/app.gen.mbt'
  $keep = [IO.File]::ReadAllText($gen)
  Add-Content -Path $gen -Value '// stale'
  $r = Invoke-Tool $Luna @('check', '--tsx-only') $proj
  Expect 'luna check fails on a stale generated file' $r 1
  Has $r 'out of date' 'luna check says the file is out of date'
  [IO.File]::WriteAllText($gen, $keep)
  Expect 'luna check passes again' (Invoke-Tool $Luna @('check', '--tsx-only') $proj)

  # ---- luna dev: dry run, a single build, then watch -> rebuild (no window)
  $r = Invoke-Tool $Luna @('dev', '--dry-run') $proj
  Expect 'luna dev --dry-run' $r
  Has $r 'entry:    app/app.luna.tsx' 'the plan names the entry'
  Has $r 'app/components.luna.tsx' 'the plan lists the imports to watch'
  $r = Invoke-Tool $Luna @('dev', '--once', '--no-run') $proj
  Expect 'luna dev --once --no-run builds the launcher' $r
  Has $r 'luna dev: build ok' 'luna dev built'

  $devOut = Join-Path $tmp 'dev.out'
  $devErr = Join-Path $tmp 'dev.err'
  $p = Start-Process -FilePath $Luna -ArgumentList @('dev', '--no-run', '--interval', '100', '--polls', '400') `
    -WorkingDirectory $proj -PassThru -NoNewWindow -RedirectStandardOutput $devOut -RedirectStandardError $devErr
  function Dev-Text {
    $t = ''
    foreach ($f in @($devOut, $devErr)) {
      try {
        $fs = [IO.File]::Open($f, 'Open', 'Read', 'ReadWrite')
        try { $t += (New-Object IO.StreamReader($fs)).ReadToEnd() } finally { $fs.Dispose() }
      } catch { }
    }
    $t
  }
  function Dev-Wait([string]$Desc, [string]$Needle, [int]$Min) {
    $until = [DateTime]::UtcNow.AddSeconds(90)
    do {
      $n = ((Dev-Text) -split [regex]::Escape($Needle)).Count - 1
      if ($n -ge $Min) { Write-Output "ok: $Desc"; return }
      Start-Sleep -Milliseconds 100
    } while ([DateTime]::UtcNow -lt $until)
    Write-Output (Dev-Text)
    throw "FAILED: $Desc (wanted $Min x '$Needle')"
  }
  try {
    Dev-Wait 'luna dev built and is watching' 'luna dev: watching' 1
    $comp = Join-Path $proj 'app/components.luna.tsx'
    $orig = [IO.File]::ReadAllText($comp)
    Start-Sleep -Milliseconds 400
    [IO.File]::WriteAllText($comp, $orig.Replace('Hello from Luna Native', 'Hello after an edit'))
    Dev-Wait 'a change in an imported file is noticed' 'app/components.luna.tsx changed' 1
    Dev-Wait 'the launcher is rebuilt' 'luna dev: build ok' 2
    Must ([IO.File]::ReadAllText($gen).Contains('Hello after an edit')) 'the generated file carries the edit'
    # a compile error is reported as file:line:col and nothing is rebuilt
    Start-Sleep -Milliseconds 400
    [IO.File]::WriteAllText($comp, $orig + "`nconst broken = ;`n")
    Dev-Wait 'the error is reported' 'has errors; keeping the previous build running' 1
    Must ((Dev-Text) -match 'app/components\.luna\.tsx:\d+:\d+: error: ') 'the diagnostic has file:line:col'
    Start-Sleep -Milliseconds 800
    $builds = ((Dev-Text) -split [regex]::Escape('luna dev: build ok')).Count - 1
    Must ($builds -eq 2) 'nothing is rebuilt while the source has an error'
    # fixing the file recovers
    Start-Sleep -Milliseconds 400
    [IO.File]::WriteAllText($comp, $orig.Replace('Hello from Luna Native', 'Hello recovered'))
    Dev-Wait 'the fix is built again' 'luna dev: build ok' 3
  } finally {
    if (-not $p.HasExited) { $p.Kill() }
  }

  # ---- luna bundle
  $r = Invoke-Tool $Luna @('bundle', '--dry-run') $proj
  Expect 'luna bundle --dry-run' $r
  Has $r 'demo-0.1.0-windows-x64.zip' 'the archive name'
  Has $r 'demo.exe' 'the binary name'
  Has $r 'licenses/luna-native/NOTICE' 'the license files are listed'
  $dist = Join-Path $tmp 'dist'
  Expect 'luna bundle builds a zip' (Invoke-Tool $Luna @('bundle', '--out', $dist) $proj)
  $zip = Join-Path $dist 'demo-0.1.0-windows-x64.zip'
  Must (Test-Path $zip) 'the zip exists'
  $x = Join-Path $tmp 'unzipped'
  Expand-Archive -Path $zip -DestinationPath $x
  foreach ($f in @('demo.exe', 'README.txt', 'licenses/luna-native/LICENSE', 'licenses/luna-native/NOTICE', 'licenses/luna-native/taffy/LICENSE-MIT')) {
    Must (Test-Path (Join-Path $x $f)) "the zip contains $f"
  }

  # ---- luna new: the workbench template
  Expect 'luna new workbench' (Invoke-Tool $Luna @('new', 'wb', '--template', 'workbench', '--dir', $tmp, '--luna-path', $Repo))
  $wb = Join-Path $tmp 'wb'
  Expect 'luna-tsx --check accepts the workbench' (Invoke-Tool $LunaTsx @('--check', 'app/app.luna.tsx') $wb)
  Expect 'luna check on the workbench' (Invoke-Tool $Luna @('check') $wb)
  $r = Invoke-Tool 'moon' @('test', 'app', '--target', 'native') $wb
  Expect 'moon test app on the workbench' $r
  Has $r 'failed: 0' 'the workbench test passes'
  Write-Output 'luna cli: all checks passed'
} finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
