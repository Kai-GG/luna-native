#!/bin/sh
set -eu
# Run under xvfb-run or an existing X11 display; xdotool supplies real input.
exe="_build/native/debug/build/tests/gtk_input/gtk_input.exe"
NO_AT_BRIDGE=1 "$exe" &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT HUP INT TERM
i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name 'Luna Native' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1))
  sleep 0.1
done
[ -n "${win:-}" ] || { echo 'window did not appear' >&2; exit 1; }
xdotool windowsize "$win" 600 400
sleep 0.5
xprop -id "$win" WM_NORMAL_HINTS | grep -q 'minimum size: 0 by 0'
xdotool windowsize "$win" 300 200
sleep 0.5
xdotool windowfocus "$win"
if [ "${LUNA_TEST_MOUSE:-0}" = 1 ]; then
  xdotool mousemove --window "$win" 150 150 click 1 || true  # the app may exit before xdotool finishes (BadWindow)
else
  xdotool key --window "$win" Tab space || true  # the app may exit before xdotool finishes (BadWindow)
fi
wait "$pid"
trap - EXIT HUP INT TERM
