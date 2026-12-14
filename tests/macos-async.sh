#!/bin/sh
# End-to-end check that the AppKit window stays live while async I/O runs.
# The async sample (cmd/async_io_macos) runs a timer, a file round trip and a
# loopback HTTP request next to the window. With --selftest-click it only
# quits once all of that arrived AND the button was clicked, so passing proves
# that a click delivered through Accessibility was handled while the async
# tasks were running, and that async results (woken from other threads) reached
# the UI. Needs an interactive session and Accessibility permission, like
# tests/macos-app.sh.
#   moon build cmd/async_io_macos --target native
#   sh tests/macos-async.sh "$(pwd)/_build/native/debug/build/cmd/async_io_macos/async_io_macos.exe"
set -eu
exe=${1:?Pass the absolute path to async_io_macos.exe}
out=$(mktemp "${TMPDIR:-/tmp}/luna-async.XXXXXX")
"$exe" --selftest-click > "$out" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -f "$out"' EXIT HUP INT TERM

i=0
while [ "$i" -lt 150 ]; do
  if osascript -e "tell application \"System Events\" to get name of window 1 of (first process whose unix id is $pid)" 2>/dev/null | grep -q 'Luna Native'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 150 ] || { echo 'Window unavailable; check Accessibility permissions' >&2; cat "$out" >&2; exit 1; }
echo "ok: window is up while async tasks run"
i=0
while kill -0 "$pid" 2>/dev/null; do
  i=$((i+1))
  if [ "$i" -gt 150 ]; then echo "FAILED: the app did not finish in 45 s" >&2; cat "$out" >&2; exit 1; fi
  osascript -e "tell application \"System Events\" to tell (first process whose unix id is $pid) to click button \"Click me while it loads\" of window 1" >/dev/null 2>&1 || true
  sleep 0.3
done
status=0
wait "$pid" || status=$?
cat "$out"
[ "$status" -eq 0 ] || { echo "FAILED: exit status $status" >&2; exit 1; }
grep -q 'luna-async: selftest passed' "$out" || { echo "FAILED: selftest did not pass" >&2; exit 1; }
grep -Eq 'clicks=[1-9]' "$out" || { echo "FAILED: no click was handled" >&2; exit 1; }
echo "ok: timer, file and HTTP results reached the UI and a click was handled meanwhile"
