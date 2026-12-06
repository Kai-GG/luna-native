#!/bin/sh
set -eu
exe=${1:?Pass the absolute path to counter_macos.exe}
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
osascript -e "$script" -e 'set position of window 1 to {100, 100}' -e 'set size of window 1 to {600, 428}' -e 'delay 0.5' -e 'click button "Increment" of window 1' -e 'end tell' >/dev/null
i=0
while [ "$i" -lt 100 ]; do
  if osascript -e "$script" -e 'get value of static texts of window 1' -e 'end tell' 2>/dev/null | grep -q 'Count: 1'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 100 ] || { echo 'First increment failed' >&2; exit 1; }
size=$(osascript -e "$script" -e 'get size of window 1' -e 'end tell')
[ "$size" = '600, 428' ] || { echo "Unexpected enlarged size: $size" >&2; exit 1; }
large=$(osascript -e "$script" -e 'get size of button "Increment" of window 1' -e 'end tell')
osascript -e "$script" -e 'set size of window 1 to {360, 268}' -e 'delay 0.5' -e 'click button "Increment" of window 1' -e 'end tell' >/dev/null
i=0
while [ "$i" -lt 100 ]; do
  if osascript -e "$script" -e 'get value of static texts of window 1' -e 'end tell' 2>/dev/null | grep -q 'Count: 2'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 100 ] || { echo 'Second increment failed' >&2; exit 1; }
size=$(osascript -e "$script" -e 'get size of window 1' -e 'end tell')
[ "$size" = '360, 268' ] || { echo "Unexpected reduced size: $size" >&2; exit 1; }
small=$(osascript -e "$script" -e 'get size of button "Increment" of window 1' -e 'end tell')
large_width=${large%%,*}; small_width=${small%%,*}
large_height=${large##*, }; small_height=${small##*, }
[ "$large_width" -gt "$small_width" ] && [ "$large_height" -gt "$small_height" ] || {
  echo "Button failed to resize: $large -> $small" >&2; exit 1;
}
osascript -e "$script" -e 'click (first button of window 1 whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 100 ]; do
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 100 ] || { echo 'Close did not stop the process' >&2; exit 1; }
wait "$pid"
trap - EXIT HUP INT TERM
echo 'macOS window, resize, button events and close passed'
