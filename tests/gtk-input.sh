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
xdotool windowfocus "$win"
xdotool key --window "$win" Tab space
wait "$pid"
trap - EXIT HUP INT TERM
