#!/bin/sh
# End-to-end check that the GTK window stays live while async I/O runs.
# The async sample (cmd/async_io) runs a timer, a file round trip and a
# loopback HTTP request next to the window. With --selftest-click it only
# quits once all of that arrived AND the button was clicked, so passing proves
# that a real X11 key press reached the app while the async tasks were running,
# and that async task results reached the UI. Run under xvfb-run:
#   moon build cmd/async_io --target native
#   xvfb-run -a sh tests/gtk-async.sh
set -eu
exe="${1:-_build/native/debug/build/cmd/async_io/async_io.exe}"
out="$(mktemp)"
NO_AT_BRIDGE=1 "$exe" --selftest-click > "$out" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -f "$out"' EXIT HUP INT TERM

win=$(xdotool search --sync --onlyvisible --name 'Luna Native' | head -n 1)
[ -n "$win" ] || { echo "FAILED: no window" >&2; cat "$out" >&2; exit 1; }
echo "ok: window $win is up while async tasks run"
xdotool windowfocus --sync "$win" || true
# Tab focuses the only button; Space presses it. Repeat Space until the app
# reports it saw the click and quits (it also needs the I/O to have finished).
xdotool key --window "$win" Tab || true
i=0
while kill -0 "$pid" 2>/dev/null; do
  i=$((i+1))
  if [ "$i" -gt 150 ]; then
    echo "FAILED: the app did not finish in 30 s" >&2
    cat "$out" >&2
    exit 1
  fi
  xdotool key --window "$win" space 2>/dev/null || true
  sleep 0.2
done
status=0
wait "$pid" || status=$?
cat "$out"
[ "$status" -eq 0 ] || { echo "FAILED: exit status $status" >&2; exit 1; }
grep -q 'luna-async: selftest passed' "$out" || { echo "FAILED: selftest did not pass" >&2; exit 1; }
grep -Eq 'clicks=[1-9]' "$out" || { echo "FAILED: no click was handled" >&2; exit 1; }
grep -q 'file=\[hello from an async file\]' "$out" || { echo "FAILED: file result missing" >&2; exit 1; }
grep -q 'http=\[hello over loopback HTTP\]' "$out" || { echo "FAILED: http result missing" >&2; exit 1; }
echo "ok: timer, file and HTTP results reached the UI and a key press was handled meanwhile"
