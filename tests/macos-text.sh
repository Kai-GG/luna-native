#!/bin/sh
# Types ASCII and Unicode (including a non-BMP code point) into the native text
# field and checks that the label follows. Notes from validation on macOS 15:
# - AXPress "click" does not focus an NSTextField; set AXFocused instead.
# - An active input method (for example pinyin) swallows spaces and shortcuts,
#   so the keyboard is switched to ABC and restored on exit.
# - System Events `keystroke` sends the "a" key for non-ASCII text, so Unicode
#   is posted as CGEvent Unicode strings by macos-input.swift.
# The host has no Edit menu, so Command-A does not select all; text appends.
set -eu
exe=${1:?Pass absolute path to text_macos.exe}
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/luna-text.XXXXXX")
pid=
prev=
cleanup() {
  [ -z "$pid" ] || kill "$pid" 2>/dev/null || true
  [ -z "$prev" ] || "$tmp/input" source "$prev" 2>/dev/null || true
  rm -rf "$tmp"
}
trap cleanup EXIT HUP INT TERM
swiftc -O "$here/macos-input.swift" -o "$tmp/input"
prev=$("$tmp/input")
"$tmp/input" source com.apple.keylayout.ABC
"$exe" &
pid=$!
i=0
while [ "$i" -lt 100 ]; do
  if osascript -e "tell application \"System Events\" to get name of window 1 of (first process whose unix id is $pid)" 2>/dev/null | grep -q 'Luna Native'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 100 ] || { echo 'Window unavailable; check Accessibility permissions' >&2; exit 1; }
script="tell application \"System Events\" to tell first process whose unix id is $pid"
osascript -e "$script" -e 'set frontmost to true' -e 'set focused of text field 1 of window 1 to true' -e 'end tell' >/dev/null
label() { osascript -e "$script" -e 'get value of static text 1 of window 1' -e 'end tell' 2>/dev/null; }
wait_label() {
  i=0
  while [ "$i" -lt 100 ]; do
    [ "$(label)" = "$1" ] && return 0
    i=$((i+1)); sleep 0.1
  done
  return 1
}
osascript -e "$script" -e 'keystroke "Hello world"' -e 'end tell' >/dev/null
wait_label 'Hello world' || { echo "Text event did not update label: [$(label)]" >&2; exit 1; }
# CJK plus U+1F319, a non-BMP code point, appended to the field.
uni=$(printf '\344\275\240\345\245\275 \360\237\214\231')
"$tmp/input" type "$uni"
wait_label "Hello world$uni" || { echo "Unicode text event did not update label: [$(label)]" >&2; exit 1; }
osascript -e "$script" -e 'click (first button of window 1 whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 100 ]; do
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 100 ] || { echo 'Close did not stop the process' >&2; exit 1; }
wait "$pid"
pid=
echo 'macOS ASCII and Unicode text input passed'
