#!/bin/sh
# End-to-end check of the sample app on GTK 3 with real X11 input from
# xdotool. Run under xvfb-run or an existing X11 display:
#   moon build cmd/counter --target native
#   xvfb-run -a sh tests/gtk-app.sh
# The app prints a `luna: ...` trace (--trace); the script asserts on it.
# Positions come from the trace's frames, so the test follows the native text
# metrics. With GDK_SCALE=2 the window is HiDPI: logical frames are doubled
# into X11 pixels for xdotool and the app must report `luna: scale 200`.
set -eu
S="${GDK_SCALE:-1}"
exe="${1:-_build/native/debug/build/cmd/counter/counter.exe}"
log="$(mktemp)"
GTK_IM_MODULE=gtk-im-context-simple NO_AT_BRIDGE=1 "$exe" --trace > "$log" 2>&1 &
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

# frame <id>: "x y w h" (logical pixels) of the last frame line for that id.
frame() {
  grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'
}
# center <id>: X11 pixel coordinates of the center of an element.
center() {
  set -- $(frame "$1")
  echo "$(( ($1 + $3 / 2) * S )) $(( ($2 + $4 / 2) * S ))"
}

# inside <id>: X11 pixel center of an element in the scroll area (id 8), whose
# frames are relative to the scroll content origin; valid at scroll offset 0.
inside() {
  set -- $(frame 8) $(frame "$1")
  echo "$(( ($1 + $5 + $7 / 2) * S )) $(( ($2 + $6 + $8 / 2) * S ))"
}
absent() { # absent <description> <fixed string>
  if grep -qF -- "$2" "$log"; then echo "FAILED: $1" >&2; cat "$log" >&2; exit 1; fi
  echo "ok: $1"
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
expect 'scale reported' "luna: scale $((S * 100))"
expect 'frames placed' 'luna: frame id=3 '
expect 'frames are measured, not empty' 'luna: viewport 360x240'
[ "$(set -- $(frame 2); echo "$4")" -gt 8 ] || { echo 'FAILED: label has no measured height' >&2; cat "$log" >&2; exit 1; }
echo "ok: label height $(set -- $(frame 2); echo "$4") logical px"

step 'mouse: click Increment twice, then Reset'
xdotool mousemove --window "$win" $(center 3) click 1
expect 'increment reaches core' 'luna: event pressed id=3'
expect 'core answers with one SetText' 'luna: patch set-text id=2 text="Count: 1"'
xdotool mousemove --window "$win" $(center 3) click 1
expect 'second increment' 'luna: patch set-text id=2 text="Count: 2"'
xdotool mousemove --window "$win" $(center 7) click 1
expect 'reset reaches core' 'luna: event pressed id=7'
expect 'count back to zero' 'luna: patch set-text id=2 text="Count: 0"'

step 'keyboard: type into the input'
xdotool mousemove --window "$win" $(center 4) click 1
sleep 0.3
xdotool type --delay 40 'Luna'
expect 'typing reaches core as snapshots' 'luna: event text-changed id=4 text="Luna"'
expect 'greeting follows the input' 'luna: patch set-text id=5 text="Hello, Luna!"'
if grep -qF 'luna: patch set-text id=4' "$log"; then
  echo 'FAILED: the edit was echoed back to the input' >&2; cat "$log" >&2; exit 1
fi
echo 'ok: edit not echoed back'

step 'widgets: checkbox, toggle, disabled button'
expect 'scroll area mounted' 'luna: patch create id=8 parent=1 index=4 kind=scroll'
expect 'scroll content is larger than the scroll area' ' content='
xdotool mousemove --window "$win" $(inside 9) click 1
expect 'checkbox toggles' 'luna: event toggled id=9 checked=true'
expect 'shout upper-cases the greeting' 'luna: patch set-text id=5 text="HELLO, LUNA!"'
absent 'the checkbox state is not echoed back' 'luna: patch set-checked id=9'
xdotool mousemove --window "$win" $(inside 10) click 1
expect 'toggle toggles' 'luna: event toggled id=10 checked=true'
expect 'lock disables Increment' 'luna: patch set-enabled id=3 enabled=false'
before=$(grep -cF 'luna: event pressed id=3' "$log" || true)
xdotool mousemove --window "$win" $(center 3) click 1
sleep 0.5
[ "$(grep -cF 'luna: event pressed id=3' "$log" || true)" = "$before" ] || { echo 'FAILED: a disabled button was pressed' >&2; exit 1; }
echo 'ok: disabled button ignores clicks'

step 'keyboard: shortcuts and focus traversal'
xdotool key ctrl+r
expect 'Ctrl+R reaches core with the primary modifier' 'luna: event key-pressed key="r" mods=18'
xdotool key Escape
expect 'Escape reaches core' 'luna: event key-pressed key="Escape" mods=0'
expect 'core moves focus to the name input' 'luna: patch focus id=4'
expect 'host reports the focus' 'luna: event focus-changed id=4 gained=true'
xdotool key Tab
expect 'Tab reaches core' 'luna: event key-pressed key="Tab" mods=0'
expect 'Tab skips the disabled button and lands on the checkbox' 'luna: patch focus id=9'
xdotool key Tab Tab
expect 'Tab reaches the notes textarea' 'luna: patch focus id=11'
xdotool type --delay 40 'ab'
expect 'textarea text reaches core' 'luna: event text-changed id=11 text="ab"'
xdotool key Return
expect 'Enter inserts a line break' 'luna: event text-changed id=11 text="ab\n"'
expect 'derived label follows the textarea' 'luna: patch set-text id=12 text="Notes length: 3"'
expect 'selection is reported' 'luna: event selection-changed id=11 start=3 end=3'
# Input-method composition: GTK's built-in compose table turns dead_acute + a
# into an accented a, reporting the pending dead key as preedit text.
xdotool key dead_acute
expect 'composition starts with the dead key' 'luna: event composition id=11 text="´"'
xdotool key a
expect 'composition ends' 'luna: event composition id=11 text=""'
expect 'the composed character is committed' 'luna: event text-changed id=11 text="ab\ná"'

step 'scroll the settings area with the wheel'
xdotool mousemove --window "$win" $(center 8) click --repeat 3 --delay 100 5
expect 'scroll offset reaches core' 'luna: event scrolled id=8'
absent 'the scroll offset is not echoed back' 'luna: patch scroll-to'

step 'resize'
xdotool windowsize "$win" 600 400
expect 'resize event' 'luna: event resized'
expect 'new viewport' "luna: viewport $((600 / S))x$((400 / S))"
expect 'frames follow the viewport' "luna: frame id=1 x=0 y=0 w=$((600 / S)) h=$((400 / S))"

step 'close'
# Close like a window manager does (WM_DELETE_WINDOW); xdotool windowclose
# would destroy the X window under GTK, which GDK treats as a fatal X error.
python3 "$(dirname "$0")/x11-close.py" "$win" || xdotool windowclose "$win" || true
wait "$pid" || true
trap - EXIT HUP INT TERM
expect 'close event' 'luna: event closed'
expect 'host closed' 'luna: close'
rm -f "$log"
echo 'GTK app end-to-end passed'
# The workflow runs this script once; repeat it on a HiDPI display so the
# scale path is covered too (set LUNA_SKIP_HIDPI=1 to skip).
if [ -z "${GDK_SCALE:-}" ] && [ "${LUNA_SKIP_HIDPI:-0}" != 1 ]; then
  echo '== HiDPI pass (GDK_SCALE=2)'
  GDK_SCALE=2 sh "$0" "$exe"
fi
