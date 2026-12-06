#!/bin/sh
set -eu
NO_AT_BRIDGE=1 _build/native/debug/build/tests/gtk_text/gtk_text.exe &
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
xdotool mousemove --window "$win" 100 80 click 1
xdotool type --window "$win" --delay 20 'Hello world'
wait "$pid"
trap - EXIT HUP INT TERM
