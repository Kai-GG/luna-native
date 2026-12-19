#!/bin/sh
# The `luna` developer CLI end to end (Linux and macOS; tests/luna-cli.ps1 is the
# Windows counterpart): `luna new` scaffolds projects that pass `luna-tsx --check`
# and `moon check`/`moon test` against this checkout (a moon.work workspace, so
# nothing is downloaded); `luna dev` regenerates, rebuilds and restarts the app
# when a file it imports changes (a stub program stands in for the window, so no
# display is needed) and keeps the previous app running while a file has errors;
# `luna bundle` verifies and packages.
#   moon build cmd/luna cmd/luna-tsx --target native
#   sh tests/luna-cli.sh [luna.exe] [luna-tsx.exe] [repo root]
set -eu
luna="${1:-_build/native/debug/build/cmd/luna/luna.exe}"
tsx="${2:-_build/native/debug/build/cmd/luna-tsx/luna-tsx.exe}"
repo="${3:-$(pwd)}"
abs() { echo "$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; }
luna="$(abs "$luna")"
tsx="$(abs "$tsx")"
repo="$(cd "$repo" && pwd)"
tmp="$(mktemp -d)"
pid=""
cleanup() { [ -n "$pid" ] && kill "$pid" 2>/dev/null || true; rm -rf "$tmp"; }
trap cleanup EXIT HUP INT TERM
fail() { echo "FAILED: $1" >&2; [ -f "$tmp/last.out" ] && cat "$tmp/last.out" >&2; [ -f "$tmp/dev.out" ] && cat "$tmp/dev.out" >&2; exit 1; }
ok() { echo "ok: $1"; }
run() { # run <description> <command...>: capture output in last.out, fail on non-zero
  desc="$1"; shift
  "$@" > "$tmp/last.out" 2>&1 || fail "$desc"
  ok "$desc"
}
expect_exit() { # expect_exit <code> <description> <command...>
  want="$1"; desc="$2"; shift 2
  set +e; "$@" > "$tmp/last.out" 2>&1; got=$?; set -e
  [ "$got" -eq "$want" ] || fail "$desc (exit $got, wanted $want)"
  ok "$desc"
}
has() { grep -qF -- "$2" "$1" || fail "$3 (no '$2' in $1)"; }
count() { grep -cF -- "$2" "$1" || true; }

# ---- usage and exit codes
"$luna" --version | grep -q '^luna ' || fail 'luna --version'
ok 'luna --version'
expect_exit 2 'an unknown command is a usage error' "$luna" frobnicate
has "$tmp/last.out" "unknown command 'frobnicate'" 'the usage error names the command'
expect_exit 2 'an unknown template is a usage error' "$luna" new x --template nope --dir "$tmp"
expect_exit 2 'a bad project name is a usage error' "$luna" new 'bad name' --dir "$tmp"
"$luna" dev --help | grep -q -- '--once' || fail 'luna dev --help'
ok 'help texts'

# ---- luna new: the basic template
run 'luna new basic' "$luna" new demo --dir "$tmp" --luna-path "$repo"
proj="$tmp/demo"
for f in moon.mod moon.work luna.json .gitignore README.md app/app.luna.tsx app/components.luna.tsx app/app.gen.mbt \
  app/launch.mbt app/moon.pkg cmd/main/main.mbt cmd/main_macos/moon.pkg cmd/main_windows/main.mbt; do
  [ -f "$proj/$f" ] || fail "luna new did not create $f"
done
ok 'every scaffolded file exists'
expect_exit 2 'luna new refuses a non-empty directory' "$luna" new demo --dir "$tmp" --luna-path "$repo"
has "$tmp/last.out" 'already exists' 'luna new explains the refusal'
cd "$proj"
run 'luna-tsx --check accepts the generated file' "$tsx" --check app/app.luna.tsx
run 'luna check (luna-tsx --check + moon check)' "$luna" check
has "$tmp/last.out" 'luna check: ok' 'luna check reports ok'
run 'moon test app (headless MemoryHost test of the template)' moon test app --target native
grep -q 'failed: 0' "$tmp/last.out" || fail 'the template test failed'

# a stale generated file fails the check with exit code 1
cp app/app.gen.mbt "$tmp/app.gen.keep"
echo '// stale' >> app/app.gen.mbt
expect_exit 1 'luna check fails on a stale generated file' "$luna" check --tsx-only
has "$tmp/last.out" 'out of date' 'luna check says the file is out of date'
cp "$tmp/app.gen.keep" app/app.gen.mbt
run 'luna check passes again' "$luna" check --tsx-only

# ---- luna dev: dry run and a single build
run 'luna dev --dry-run' "$luna" dev --dry-run
has "$tmp/last.out" 'entry:    app/app.luna.tsx' 'the plan names the entry'
has "$tmp/last.out" 'app/components.luna.tsx' 'the plan lists the imports to watch'
has "$tmp/last.out" 'moon build cmd/main' 'the plan names the build'
run 'luna dev --once --no-run builds the launcher' "$luna" dev --once --no-run
has "$tmp/last.out" 'luna dev: build ok' 'luna dev built'
has "$tmp/last.out" 'not starting the app' 'luna dev did not start the app'

# ---- luna dev: watch, rebuild, restart (a stub program is the "window")
stub="$tmp/stub.sh"
cat > "$stub" <<'STUB'
#!/bin/sh
echo "started $$" >> "$LUNA_STUB_LOG"
trap 'echo "stopped $$" >> "$LUNA_STUB_LOG"; exit 0' TERM INT
while true; do sleep 0.1; done
STUB
chmod +x "$stub"
export LUNA_STUB_LOG="$tmp/stub.log"
: > "$LUNA_STUB_LOG"
out="$tmp/dev.out"
"$luna" dev --run-with "$stub" --interval 100 --polls 600 > "$out" 2>&1 &
pid=$!
wait_for() { # wait_for <description> <file> <fixed string> <count>
  i=0
  while [ "$i" -lt 600 ]; do
    [ "$(count "$2" "$3")" -ge "$4" ] && { ok "$1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  fail "$1 (wanted $4 x '$3' in $2)"
}
wait_for 'luna dev started the app' "$LUNA_STUB_LOG" 'started' 1
wait_for 'luna dev is watching' "$out" 'luna dev: watching' 1
# an edit of an imported file (not the entry) regenerates, rebuilds and restarts
sleep 0.3
cp app/components.luna.tsx "$tmp/components.keep"
sed -i.bak 's/Hello from Luna Native/Hello after an edit/' app/components.luna.tsx
wait_for 'a change in an imported file is noticed' "$out" 'app/components.luna.tsx changed' 1
wait_for 'the app is stopped and restarted' "$LUNA_STUB_LOG" 'started' 2
wait_for 'the old app was stopped gracefully' "$LUNA_STUB_LOG" 'stopped' 1
has "$out" 'luna dev: generated app/app.gen.mbt' 'the generated file was rewritten'
grep -q 'Hello after an edit' app/app.gen.mbt || fail 'the generated file does not carry the edit'
ok 'the generated file carries the edit'
# a compile error keeps the previous app running
sleep 0.3
printf '\nconst broken = ;\n' >> app/components.luna.tsx
wait_for 'the error is reported' "$out" 'has errors; keeping the previous build running' 1
grep -Eq 'app/components\.luna\.tsx:[0-9]+:[0-9]+: error: ' "$out" || fail 'the diagnostic is not file:line:col: error: ...'
ok 'the diagnostic has file:line:col'
sleep 1
[ "$(count "$LUNA_STUB_LOG" 'started')" -eq 2 ] || fail 'the app was restarted although the source has an error'
ok 'the previous app keeps running while the source has an error'
# fixing the file recovers
sleep 0.3
cp "$tmp/components.keep" app/components.luna.tsx
sed -i.bak 's/Hello from Luna Native/Hello recovered/' app/components.luna.tsx
wait_for 'the fix restarts the app again' "$LUNA_STUB_LOG" 'started' 3
kill "$pid" 2>/dev/null || true
pid=""
sleep 0.5
rm -f app/*.bak

# ---- luna dev --once runs the app until it exits
cat > "$tmp/exits.sh" <<'STUB'
#!/bin/sh
echo "ran" >> "$LUNA_STUB_LOG"
exit 0
STUB
chmod +x "$tmp/exits.sh"
: > "$LUNA_STUB_LOG"
run 'luna dev --once runs the app to its exit' "$luna" dev --once --run-with "$tmp/exits.sh"
[ "$(count "$LUNA_STUB_LOG" 'ran')" -eq 1 ] || fail 'luna dev --once did not run the app once'

# ---- luna bundle
run 'luna bundle --dry-run' "$luna" bundle --dry-run
has "$tmp/last.out" 'moon build cmd/main' 'the dry run names the build'
case "$(uname -s)" in
  Darwin) has "$tmp/last.out" 'package-macos.sh' 'the dry run packs the .app with scripts/package-macos.sh' ;;
  *) has "$tmp/last.out" 'licenses/luna-native/NOTICE' 'the dry run lists the license files' ;;
esac
run 'luna bundle --dry-run --platform windows' "$luna" bundle --dry-run --platform windows
has "$tmp/last.out" 'demo-0.1.0-windows-x64.zip' 'the windows archive name'
has "$tmp/last.out" 'demo.exe' 'the windows binary name'
run 'luna bundle --dry-run --platform macos' "$luna" bundle --dry-run --platform macos
has "$tmp/last.out" 'package-macos.sh' 'the macos plan uses scripts/package-macos.sh'
case "$(uname -s)" in
  Linux)
    run 'luna bundle builds a tarball' "$luna" bundle --out "$tmp/dist"
    tgz="$tmp/dist/demo-0.1.0-linux-x64.tar.gz"
    [ -f "$tgz" ] || fail 'no tarball'
    for member in demo README.txt licenses/luna-native/LICENSE licenses/luna-native/NOTICE licenses/luna-native/taffy/LICENSE-MIT; do
      tar -tzf "$tgz" | grep -qx "$member" || fail "the tarball is missing $member"
    done
    d="$(mktemp -d)"; tar -xzf "$tgz" -C "$d"
    test -x "$d/demo" || fail 'the binary is not executable'
    cmp "$d/licenses/luna-native/LICENSE" "$repo/LICENSE" || fail 'LICENSE differs'
    cmp "$d/licenses/luna-native/NOTICE" "$repo/NOTICE" || fail 'NOTICE differs'
    rm -rf "$d"
    ok 'the tarball has the binary, README and the license files'
    ;;
  Darwin)
    run 'luna bundle builds a signed .app and a zip' "$luna" bundle --out "$tmp/dist"
    zip="$tmp/dist/demo-0.1.0-macos-arm64.zip"
    [ -f "$zip" ] || fail 'no zip'
    d="$(mktemp -d)"; ditto -x -k "$zip" "$d"
    test -x "$d/demo.app/Contents/MacOS/demo" || fail 'the .app has no binary'
    test -s "$d/demo.app/Contents/Resources/NOTICE" || fail 'the .app has no NOTICE'
    plutil -lint "$d/demo.app/Contents/Info.plist" > /dev/null || fail 'bad Info.plist'
    codesign --verify --deep --strict "$d/demo.app" || fail 'the .app is not signed'
    rm -rf "$d"
    ok 'the .app zip is complete and signed'
    ;;
esac

# ---- luna new: the workbench template
cd "$tmp"
run 'luna new workbench' "$luna" new wb --template workbench --dir "$tmp" --luna-path "$repo"
cd "$tmp/wb"
[ -f app/format.luna.tsx ] || fail 'the workbench has no format.luna.tsx'
run 'luna-tsx --check accepts the workbench' "$tsx" --check app/app.luna.tsx
run 'luna check on the workbench' "$luna" check
run 'moon test app on the workbench' moon test app --target native
grep -q 'failed: 0' "$tmp/last.out" || fail 'the workbench test failed'
echo 'luna cli: all checks passed'
