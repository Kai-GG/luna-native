#!/bin/sh
# End-to-end check of the TSX todo example (examples/tsx_todo, compiled from
# app.luna.tsx by luna-tsx) on AppKit through Accessibility automation (System
# Events) and CGEvent keyboard input. The automation process needs
# Accessibility permission and an interactive user session. The script asserts
# on native control state, the `luna: ...` trace (--trace) and the app's own
# `todos: ...` effect line.
#   moon build cmd/tsx_todo_macos --target native
#   sh tests/macos-tsx.sh "$(pwd)/_build/native/debug/build/cmd/tsx_todo_macos/tsx_todo_macos.exe"
set -eu
exe=${1:?Pass the absolute path to tsx_todo_macos.exe}
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/luna-tsx.XXXXXX")
log="$tmp/trace.log"
pid=
prev=
cleanup() {
  [ -z "$pid" ] || kill "$pid" 2>/dev/null || true
  [ -z "$prev" ] || "$tmp/input" source "$prev" 2>/dev/null || true
  if [ -n "${LUNA_KEEP_LOG:-}" ]; then cp "$log" "$LUNA_KEEP_LOG" 2>/dev/null || true; fi
  rm -rf "$tmp"
}
trap cleanup EXIT HUP INT TERM
expect() { # expect <fixed string> [minimum number of matching lines]
  want=${2:-1}
  i=0
  while [ "$i" -lt 100 ]; do
    if [ "$(grep -cF -- "$1" "$log" 2>/dev/null || true)" -ge "$want" ]; then echo "ok: $1"; return 0; fi
    i=$((i+1)); sleep 0.1
  done
  echo "FAILED: trace line missing: $1" >&2; cat "$log" >&2; exit 1
}
swiftc -O "$here/macos-input.swift" -o "$tmp/input"
prev=$("$tmp/input")
"$tmp/input" source com.apple.keylayout.ABC || echo "warning: could not select the ABC layout" >&2
"$exe" --trace > "$log" 2>&1 &
pid=$!
i=0
while [ "$i" -lt 150 ]; do
  if osascript -e "tell application \"System Events\" to get name of window 1 of (first process whose unix id is $pid)" 2>/dev/null | grep -q 'Luna TSX Todos'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 150 ] || { echo 'Window unavailable; check Accessibility permissions' >&2; cat "$log" >&2; exit 1; }
script="tell application \"System Events\" to tell first process whose unix id is $pid"
ui() { # ui <role> <title> <applescript lines...>: run on the first matching element
  role=$1; title=$2; shift 2
  cond="role of e is \"$role\""
  [ -z "$title" ] || cond="$cond and title of e is \"$title\""
  osascript -e "$script" -e 'set hit to false' -e 'set res to ""' \
    -e 'set els to entire contents of window 1' -e 'repeat with e in els' -e 'try' \
    -e "if $cond then" "$@" -e 'set hit to true' -e 'end if' -e 'on error m' -e 'log "ui error: " & m' -e 'end try' \
    -e 'if hit then exit repeat' -e 'end repeat' \
    -e 'if not hit then error "element not found: '"$role $title"'"' -e 'res' -e 'end tell'
}
count() { grep -cF -- "$1" "$log" 2>/dev/null || true; }

echo '== mount'
expect 'todos: total=3 open=2 done=1'
expect 'luna: patch set-menu window=0 menus=1'
expect 'luna: patch create id=17 parent=16 index=0 kind=input'
expect 'luna: patch set-enabled id=18 enabled=false'
expect 'luna: patch create id=1073741824 parent=25 index=0 kind=row'
# The app declares a 460x560 content area: the window is that wide, and as tall
# plus its title bar (System Events reports the frame size).
expect 'luna: patch set-window-size window=0 size=460x560'
size=$(osascript -e "$script" -e 'set s to size of window 1' -e 'return ((item 1 of s) as integer as text) & "x" & ((item 2 of s) as integer as text)' -e 'end tell')
w=${size%x*}; h=${size#*x}
{ [ "$w" = 460 ] && [ "$h" -ge 560 ] && [ "$h" -le 620 ]; } || { echo "FAILED: window is ${size}, wanted 460 wide and 560 + title bar tall" >&2; cat "$log" >&2; exit 1; }
echo "ok: window opened at the declared size (${size} with the title bar)"
osascript -e "$script" -e 'set position of window 1 to {100, 100}' -e 'set size of window 1 to {480, 700}' -e 'end tell' >/dev/null
expect 'luna: event resized'

echo '== type a todo and add it'
osascript -e "$script" -e 'set frontmost to true' -e 'set focused of text field 1 of window 1 to true' -e 'end tell' >/dev/null
osascript -e "$script" -e 'keystroke "Buy milk"' -e 'end tell' >/dev/null
expect 'luna: event text-changed id=17 text="Buy milk"'
expect 'luna: patch set-enabled id=18 enabled=true'
osascript -e "$script" -e 'click button "Add" of window 1' -e 'end tell' >/dev/null
expect 'luna: event pressed id=18'
expect 'todos: total=4 open=3 done=1'
expect 'luna: patch create id=1073741834 parent=25 index=3 kind=row'
expect 'luna: patch set-text id=7 text="4"'
ui AXCheckBox 'Buy milk' -e 'set res to value of e' >/dev/null
echo 'ok: one keyed row appended with a native checkbox'

echo '== toggle, filter, delete, clear completed'
ui AXCheckBox 'Compile it to MoonBit' -e 'click e' >/dev/null
expect 'luna: event toggled id='
expect 'todos: total=4 open=2 done=2'
osascript -e "$script" -e 'click button "Open" of window 1' -e 'end tell' >/dev/null
expect 'luna: event pressed id=21'
expect 'luna: patch set-enabled id=21 enabled=false'
expect 'luna: patch set-text id=20 text="All"'
ui AXButton All -e 'click e' >/dev/null
expect 'luna: event pressed id=20'
ui AXButton Delete -e 'click e' >/dev/null
expect 'todos: total=3 open=2 done=1' 2
osascript -e "$script" -e 'set frontmost to true' -e 'click menu item "Clear completed" of menu "Tasks" of menu bar item "Tasks" of menu bar 1' -e 'end tell' >/dev/null
expect 'luna: event menu-selected id=1'
expect 'todos: total=2 open=2 done=0'

echo '== keyboard: Escape clears the draft'
osascript -e "$script" -e 'set frontmost to true' -e 'set focused of text field 1 of window 1 to true' -e 'end tell' >/dev/null
osascript -e "$script" -e 'keystroke "x"' -e 'end tell' >/dev/null
expect 'luna: event text-changed id=17 text="x"'
osascript -e "$script" -e 'key code 53' -e 'end tell' >/dev/null
expect 'luna: event key-pressed key="Escape" mods=0'
expect 'luna: patch set-text id=17 text=""'

echo '== the skeleton was built once'
for id in 3 4 15 17 18 24; do
  [ "$(count "luna: patch create id=$id ")" -eq 1 ] || { echo "FAILED: static element id=$id was created more than once" >&2; cat "$log" >&2; exit 1; }
done
echo 'ok: every static element was created exactly once'

echo '== clean close'
osascript -e "$script" -e 'click (first button of window "Luna TSX Todos" whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 100 ]; do i=$((i+1)); sleep 0.1; done
[ "$i" -lt 100 ] || { echo 'Close did not stop the process' >&2; exit 1; }
wait "$pid"
pid=
expect 'luna: event close-requested window=0'
expect 'luna: close'
echo 'macOS TSX app end-to-end passed'
