#!/bin/sh
# End-to-end check of the sample app on GTK 3 with real X11 input from
# xdotool. Run under xvfb-run or an existing X11 display:
#   moon build cmd/counter --target native
#   xvfb-run -a sh tests/gtk-app.sh
# The app prints a `luna: ...` trace (--trace); the script asserts on it.
set -eu
exe="${1:-_build/native/debug/build/cmd/counter/counter.exe}"
log="$(mktemp)"
NO_AT_BRIDGE=1 "$exe" --trace > "$log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -f "$log"' EXIT HUP INT TERM

step() { echo "== $*"; }
expect() { # expect <description> <fixed string> [count]
  want="${3:-1}"
  i=0
  while [ "$i" -lt 50 ]; do
    got=$(grep -cF -- "$2" "$log" || true)
    [ "$got" -ge "$want" ] && { echo "ok: $1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  echo "FAILED: $1 (wanted $want x '$2')" >&2
  cat "$log" >&2
  exit 1
}

i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name 'Luna Native' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "${win:-}" ] || { echo 'window did not appear' >&2; cat "$log" >&2; exit 1; }
xdotool windowfocus "$win" || true

step 'mount'
expect 'first batch mounted' 'luna: patch create id=1 parent=0 index=0 kind=column'
expect 'count label mounted' 'luna: patch create id=2 parent=1 index=0 kind=label text="Count: 0"'
expect 'input mounted' 'luna: patch create id=4 parent=1 index=2 kind=input'
expect 'frames placed' 'luna: frame id=3 x=0 y=40'

step 'mouse: click Increment twice, then Reset'
xdotool mousemove --window "$win" 88 58 click 1
expect 'increment reaches core' 'luna: event pressed id=3'
expect 'core answers with one SetText' 'luna: patch set-text id=2 text="Count: 1"'
xdotool mousemove --window "$win" 88 58 click 1
expect 'second increment' 'luna: patch set-text id=2 text="Count: 2"'
xdotool mousemove --window "$win" 272 58 click 1
expect 'reset reaches core' 'luna: event pressed id=7'
expect 'count back to zero' 'luna: patch set-text id=2 text="Count: 0"'

step 'keyboard: type into the input'
xdotool mousemove --window "$win" 180 100 click 1
sleep 0.3
xdotool type --delay 40 'Luna'
expect 'typing reaches core as snapshots' 'luna: event text-changed id=4 text="Luna"'
expect 'greeting follows the input' 'luna: patch set-text id=5 text="Hello, Luna!"'
if grep -qF 'luna: patch set-text id=4' "$log"; then
  echo 'FAILED: the edit was echoed back to the input' >&2; cat "$log" >&2; exit 1
fi
echo 'ok: edit not echoed back'

step 'resize'
xdotool windowsize "$win" 600 400
expect 'resize event' 'luna: event resized'
expect 'new viewport' 'luna: viewport 600x400'
expect 'frames follow the viewport' 'luna: frame id=1 x=0 y=0 w=600 h=400'

step 'close'
xdotool windowclose "$win" || true
wait "$pid" || true
trap - EXIT HUP INT TERM
expect 'close event' 'luna: event closed'
expect 'host closed' 'luna: close'
rm -f "$log"
echo 'GTK app end-to-end passed'
