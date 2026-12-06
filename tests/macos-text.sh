#!/bin/sh
set -eu
exe=${1:?Pass absolute path to text_macos.exe}
"$exe" &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT HUP INT TERM
i=0
while [ "$i" -lt 100 ]; do
  if osascript -e "tell application \"System Events\" to get name of window 1 of (first process whose unix id is $pid)" 2>/dev/null | grep -q 'Luna Native'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 100 ] || { echo 'Window unavailable; check Accessibility permissions' >&2; exit 1; }
script="tell application \"System Events\" to tell first process whose unix id is $pid"
osascript -e "$script" -e 'set frontmost to true' -e 'click text field 1 of window 1' -e 'keystroke "Hello world"' -e 'end tell' >/dev/null
i=0
while [ "$i" -lt 100 ]; do
  if osascript -e "$script" -e 'get value of static texts of window 1' -e 'end tell' 2>/dev/null | grep -q 'Hello world'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 100 ] || { echo 'Text event did not update label' >&2; exit 1; }
osascript -e "$script" -e 'click (first button of window 1 whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
wait "$pid"
trap - EXIT HUP INT TERM
echo 'macOS text input passed'
