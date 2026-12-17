#!/bin/sh
# `luna-tsx --watch` end to end: compile once, recompile when the file changes
# (polling mtime and size, no OS watcher), report a syntax error as
# `file:line:col: error: ...` while keeping the previous output, and recover
# when the file is fixed. The generated file carries `// @luna-tsx file:line:col`
# source markers and `--check` accepts it afterwards.
#   moon build cmd/luna-tsx --target native
#   sh tests/tsx-watch.sh
set -eu
exe="${1:-_build/native/debug/build/cmd/luna-tsx/luna-tsx.exe}"
src_app="${2:-examples/tsx_todo/app.luna.tsx}"
dir="$(mktemp -d)"
out="$dir/watch.out"
pid=""
cleanup() { [ -n "$pid" ] && kill "$pid" 2>/dev/null || true; rm -rf "$dir"; }
trap cleanup EXIT HUP INT TERM
cp "$src_app" "$dir/app.luna.tsx"
fail() { echo "FAILED: $1" >&2; cat "$out" >&2; exit 1; }
wait_for() { # wait_for <description> <fixed string> <count>
  i=0
  while [ "$i" -lt 100 ]; do
    [ "$(grep -cF -- "$2" "$out" || true)" -ge "$3" ] && { echo "ok: $1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  fail "$1 (wanted $3 x '$2')"
}

"$exe" --watch --watch-interval 100 --watch-polls 150 "$dir/app.luna.tsx" > "$out" 2>&1 &
pid=$!
wait_for 'compiled once at start' 'luna-tsx: compiled ' 1
wait_for 'watching' 'luna-tsx: watching 1 file(s)' 1
[ -f "$dir/app.gen.mbt" ] || fail 'no generated file'
grep -q '^// @luna-tsx app.luna.tsx:[0-9]*:[0-9]*' "$dir/app.gen.mbt" || grep -q '// @luna-tsx .*app.luna.tsx:[0-9]*:[0-9]*' "$dir/app.gen.mbt" || fail 'no @luna-tsx source markers in the generated file'
echo 'ok: source markers are present'

# an edit (a new size) recompiles
sleep 0.3
printf '\n// edited\n' >> "$dir/app.luna.tsx"
wait_for 'recompiled after an edit' 'luna-tsx: compiled ' 2

# a syntax error is reported with file:line:col and the previous output stays
cp "$dir/app.gen.mbt" "$dir/before.gen.mbt"
sleep 0.3
printf 'const broken = ;\n' >> "$dir/app.luna.tsx"
wait_for 'the error has file:line:col' 'app.luna.tsx:' 1
grep -Eq 'app\.luna\.tsx:[0-9]+:[0-9]+: error: ' "$out" || fail 'the diagnostic is not file:line:col: error: ...'
wait_for 'the previous output is kept' 'keeping the previous output' 1
cmp -s "$dir/app.gen.mbt" "$dir/before.gen.mbt" || fail 'the generated file changed although the source has an error'
echo 'ok: the generated file is untouched by a broken edit'

# fixing the file recovers
sleep 0.3
cp "$src_app" "$dir/app.luna.tsx"
printf '\n// fixed, a different size\n' >> "$dir/app.luna.tsx"
wait_for 'recovered after the fix' 'luna-tsx: compiled ' 3

kill "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
pid=""
"$exe" --check "$dir/app.luna.tsx" > "$dir/check.out" 2>&1 || { cat "$dir/check.out" >&2; fail '--check rejects what --watch generated'; }
echo 'ok: --check agrees with the watched output'
echo 'luna-tsx --watch end-to-end passed'
