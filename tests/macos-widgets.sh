#!/bin/sh
# End-to-end check of the widgets gallery (examples/widgets, compiled from
# app.luna.tsx by luna-tsx) on AppKit through Accessibility automation (System
# Events) plus CGEvent mouse input. The automation process needs Accessibility
# permission and an interactive user session. Covers: images decoded by
# ImageIO/NSImage (PNG, JPEG, raw RGBA, a corrupt file), NSPopUpButton,
# NSSlider, NSProgressIndicator, the right-click context menu, the keyboard
# shortcuts and the keyed <For> reorder that must move the native views instead
# of recreating them (the typed text survives in the native field).
#   moon build cmd/widgets_macos --target native
#   sh tests/macos-widgets.sh "$(pwd)/_build/native/debug/build/cmd/widgets_macos/widgets_macos.exe"
set -eu
exe=${1:?Pass the absolute path to widgets_macos.exe}
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/luna-widgets.XXXXXX")
log="$tmp/trace.log"
pid=
cleanup() {
  [ -z "$pid" ] || kill "$pid" 2>/dev/null || true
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
absent() { # absent <description> <fixed string>
  if grep -qF -- "$2" "$log"; then echo "FAILED: $1" >&2; cat "$log" >&2; exit 1; fi
  echo "ok: $1"
}
count() { grep -cF -- "$1" "$log" 2>/dev/null || true; }
swiftc -O "$here/macos-input.swift" -o "$tmp/input"
"$tmp/input" source com.apple.keylayout.ABC || echo "warning: could not select the ABC layout" >&2
LUNA_VISUAL_READBACK=1 "$exe" --trace > "$log" 2>&1 &
pid=$!
i=0
while [ "$i" -lt 150 ]; do
  if osascript -e "tell application \"System Events\" to get name of window 1 of (first process whose unix id is $pid)" 2>/dev/null | grep -q 'Luna Widgets'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 150 ] || { echo 'Window unavailable; check Accessibility permissions' >&2; cat "$log" >&2; exit 1; }
script="tell application \"System Events\" to tell first process whose unix id is $pid"
ax() { osascript -e "$script" -e 'set frontmost to true' "$@" -e 'end tell'; }

echo '== mount: widgets are created, decoded by the OS and their state follows'
expect 'luna: patch create id=7 parent=6 index=0 kind=image'
expect 'luna: patch set-image id=7 source=encoded format=png bytes=79'
expect 'luna: patch set-image id=8 source=encoded format=jpeg bytes=214'
expect 'luna: patch set-image-fit id=8 fit=cover'
expect 'luna: patch set-image id=9 source=rgba size=2x2 bytes=16'
expect 'luna: patch create id=16 parent=14 index=1 kind=select'
expect 'luna: patch set-options id=16 options="Light","Dark","System"'
expect 'luna: patch set-range id=19 min=0 max=100 step=5'
expect 'luna: patch set-value id=19 value=40'
expect 'luna: patch set-progress id=21 value=0.4 indeterminate=false'
expect 'luna: patch set-context-menu id=24 items=4'
expect 'luna: event image-decoded id=7 size=16x8'
expect 'luna: event image-decoded id=8 size=32x16'
expect 'luna: event image-decoded id=9 size=2x2'
expect 'luna: event image-decoded id=10 size=0x0'
expect 'luna: patch set-text id=12 text="png 16x8, jpeg 32x16, corrupt rejected"'
expect_frame=$(grep -F 'luna: frame id=11 ' "$log" | tail -n 1)
case "$expect_frame" in *' w=16 h=8'*) echo 'ok: the unsized image takes its natural size (16x8)' ;; *) echo "FAILED: natural image size: $expect_frame" >&2; exit 1 ;; esac

echo '== select: the popup button reports the user choice'
ax -e 'click pop up button 1 of window 1' -e 'delay 0.5' -e 'click menu item "Dark" of menu 1 of pop up button 1 of window 1' >/dev/null
expect 'luna: event option-selected id=16 index=1'
expect 'luna: patch set-text id=17 text="Theme: Dark"'
absent 'no selection echo back to the control' 'luna: patch set-selected id=16 index=1'

echo '== slider: the native slider reports a snapped value'
ax -e 'perform action "AXIncrement" of slider 1 of window 1' >/dev/null 2>&1 || true
i=0
while [ "$i" -lt 30 ] && ! grep -qF 'luna: event value-changed id=19 value=' "$log"; do i=$((i+1)); sleep 0.1; done
if ! grep -qF 'luna: event value-changed id=19 value=' "$log"; then
  # an accessibility client may only set the value; the position range is the shim's 0..20
  ax -e 'set value of slider 1 of window 1 to 14' >/dev/null
fi
expect 'luna: event value-changed id=19 value='
v=$(grep -F 'luna: event value-changed id=19 value=' "$log" | tail -n 1 | sed -E 's/.*value=([0-9.]+).*/\1/')
case "$v" in *.*) echo "FAILED: slider value $v is not a multiple of the step 5" >&2; exit 1 ;; esac
[ $(( v % 5 )) -eq 0 ] || { echo "FAILED: slider value $v is not a multiple of the step 5" >&2; exit 1; }
echo "ok: the value $v is a multiple of the step"
expect "luna: patch set-text id=20 text=\"Volume: $v\""
expect 'luna: patch set-progress id=21 value='
[ "$(count 'luna: patch set-value id=19 ')" -eq 1 ] || { echo 'FAILED: the slider was told its own value back' >&2; cat "$log" >&2; exit 1; }
echo 'ok: no set-value was echoed to the slider'

echo '== progress: indeterminate is a patch'
ax -e 'click checkbox "Busy" of window 1' >/dev/null
expect 'luna: event toggled id=22 checked=true'
expect 'luna: patch set-progress id=23 value=0 indeterminate=true'

echo '== context menu: right click shows a native NSMenu'
center=$(osascript -e "$script" -e 'set out to ""' -e 'repeat with e in (entire contents of window 1)' -e 'try' \
  -e 'if (value of e as text) contains "Right-click" then' \
  -e 'set p to position of e' -e 'set s to size of e' \
  -e 'set out to (((item 1 of p) + (item 1 of s) / 2) as integer as text) & " " & (((item 2 of p) + (item 2 of s) / 2) as integer as text)' \
  -e 'exit repeat' -e 'end if' -e 'end try' -e 'end repeat' -e 'out' -e 'end tell')
if [ -z "$center" ]; then
  # System Events does not list the styled label: place the click from the host's frame trace, anchored on a
  # control it does list (the Reverse button): content origin = its screen position minus its logical frame.
  bid=$(grep -F 'kind=button text="Reverse"' "$log" | tail -n 1 | sed -E 's/.*patch create id=([0-9]+) .*/\1/')
  bframe=$(grep -F "luna: frame id=$bid " "$log" | tail -n 1)
  frame=$(grep -F 'luna: frame id=24 ' "$log" | tail -n 1)
  [ -n "$bid" ] && [ -n "$bframe" ] && [ -n "$frame" ] || { echo 'FAILED: could not find the context menu target' >&2; cat "$log" >&2; exit 1; }
  num() { echo "$1" | sed -E "s/.* $2=(-?[0-9]+).*/\1/"; }
  bpos=$(osascript -e "$script" -e 'set p to position of button "Reverse" of window 1' \
    -e 'return ((item 1 of p) as integer as text) & " " & ((item 2 of p) as integer as text)' -e 'end tell')
  ox=$(( ${bpos% *} - $(num "$bframe" x) )); oy=$(( ${bpos#* } - $(num "$bframe" y) ))
  center="$(( ox + $(num "$frame" x) + $(num "$frame" w) / 2 )) $(( oy + $(num "$frame" y) + $(num "$frame" h) / 2 ))"
  echo "note: context menu target placed from the frame trace (Reverse button at $bpos, content origin $ox,$oy)"
fi
echo "context menu target at $center"
ax -e 'set frontmost to true' >/dev/null
"$tmp/input" rightclick $center
sleep 0.8
if ! grep -qF 'luna-menu: right mouse event type=3' "$log"; then
  echo 'note: the right click never reached the app; trying a control-click' >&2
  "$tmp/input" ctrlclick $center
  sleep 0.8
fi
osascript -e 'tell application "System Events" to key code 125' >/dev/null
sleep 0.2
osascript -e 'tell application "System Events" to key code 36' >/dev/null
i=0
while [ "$i" -lt 30 ] && ! grep -qF 'luna: event menu-selected id=25' "$log"; do i=$((i+1)); sleep 0.1; done
if ! grep -qF 'luna: event menu-selected id=25' "$log"; then
  # the keys did not choose the first item: list the menu items System Events sees, then click Copy under the pointer
  echo 'note: no menu-selected after Down+Return; menu items seen by System Events:' >&2
  osascript -e "$script" -e 'set out to ""' -e 'repeat with e in (entire contents)' -e 'try' \
    -e 'if role of e is "AXMenuItem" then set out to out & (title of e) & " @ " & ((item 1 of (position of e)) as integer as text) & "," & ((item 2 of (position of e)) as integer as text) & linefeed' \
    -e 'end try' -e 'end repeat' -e 'out' -e 'end tell' >&2 || true
  echo "screen bounds: $(osascript -e 'tell application "Finder" to get bounds of window of desktop' 2>&1)" >&2
  echo "window: $(osascript -e "$script" -e 'return (position of window 1 as text) & " size " & (size of window 1 as text)' -e 'end tell' 2>&1)" >&2
  osascript -e "$script" -e 'set out to ""' -e 'repeat with e in (entire contents of window 1)' -e 'set line to ""' \
    -e 'try' -e 'set line to line & (role of e)' -e 'end try' \
    -e 'try' -e 'set line to line & " @ " & ((item 1 of (position of e)) as integer as text) & "," & ((item 2 of (position of e)) as integer as text) & " size " & ((item 1 of (size of e)) as integer as text) & "x" & ((item 2 of (size of e)) as integer as text)' -e 'end try' \
    -e 'try' -e 'set line to line & " | " & (value of e as text)' -e 'end try' \
    -e 'set out to out & line & linefeed' -e 'end repeat' -e 'out' -e 'end tell' >&2 || true
  cx=${center% *}; cy=${center#* }
  osascript -e "$script" -e 'set hit to false' -e 'repeat with e in (entire contents)' -e 'try' \
    -e "if role of e is \"AXMenuItem\" and title of e is \"Copy\" and (item 2 of (position of e)) > $cy - 5 then" -e 'click e' -e 'set hit to true' -e 'end if' \
    -e 'end try' -e 'if hit then exit repeat' -e 'end repeat' -e 'end tell' >/dev/null 2>&1 || true
fi
expect 'luna: event menu-selected id=25'
expect 'luna: patch set-text id=29 text="menu: copy"'

echo '== keyboard shortcuts'
ax -e 'keystroke "s" using command down' >/dev/null
expect 'luna: event key-pressed key="s" mods=24'
expect 'luna: patch set-text id=30 text="Saved 1 times'
ax -e 'keystroke "z" using {command down, shift down}' >/dev/null
expect 'luna: patch set-text id=30 text="Saved 0 times'
ax -e 'keystroke "s" using {command down, option down}' >/dev/null
expect 'luna: event key-pressed key="s" mods=28'
sleep 0.3
[ "$(count 'luna: patch set-text id=30 ')" -eq 2 ] || { echo 'FAILED: only the declared chords may change the counter' >&2; cat "$log" >&2; exit 1; }
echo 'ok: exactly the declared chords activated their shortcuts'

echo '== keyed <For> reorder moves native views'
rows=36
row1=$(grep -E "luna: patch create id=[0-9]+ parent=$rows index=0 kind=row" "$log" | head -n 1 | sed -E 's/.* id=([0-9]+) .*/\1/')
in1=$(grep -E "luna: patch create id=[0-9]+ parent=$row1 index=0 kind=input" "$log" | head -n 1 | sed -E 's/.* id=([0-9]+) .*/\1/')
[ -n "$row1" ] && [ -n "$in1" ] || { echo 'FAILED: could not find the first list row' >&2; cat "$log" >&2; exit 1; }
ax -e 'set focused of text field 1 of window 1 to true' >/dev/null
ax -e 'keystroke "abc"' >/dev/null
expect "luna: event text-changed id=$in1 text=\"abc\""
creates=$(count 'kind=input')
removes=$(count 'luna: patch remove')
ax -e 'click button "Reverse" of window 1' >/dev/null
expect 'luna: patch move id='
expect 'luna: patch set-text id=34 text="Order: gamma,beta,alpha"'
[ "$(count 'kind=input')" -eq "$creates" ] || { echo 'FAILED: a row input was created again by the reorder' >&2; cat "$log" >&2; exit 1; }
[ "$(count 'luna: patch remove')" -eq "$removes" ] || { echo 'FAILED: a row was removed by the reorder' >&2; cat "$log" >&2; exit 1; }
echo 'ok: the reorder created and removed nothing'
# the typed text lives in the native field: it is still there, now in the last row
sleep 0.3
val=$(ax -e 'get value of text field 3 of window 1')
[ "$val" = "abc" ] || { echo "FAILED: the moved field shows \"$val\", wanted \"abc\"" >&2; exit 1; }
echo 'ok: the moved native field kept its text (view identity)'
ax -e 'click button "Rotate" of window 1' >/dev/null
expect 'luna: patch set-text id=34 text="Order: beta,alpha,gamma"'
[ "$(count 'kind=input')" -eq "$creates" ] || { echo 'FAILED: a row input was created again by the rotation' >&2; exit 1; }

echo '== every static widget was created exactly once'
for id in 7 8 9 10 11 16 19 21 23 24; do
  [ "$(count "luna: patch create id=$id ")" -eq 1 ] || { echo "FAILED: element id=$id was created more than once" >&2; cat "$log" >&2; exit 1; }
done
echo 'ok: the skeleton was built once'

echo '== clean close'
osascript -e "$script" -e 'click (first button of window "Luna Widgets" whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 100 ]; do i=$((i+1)); sleep 0.1; done
[ "$i" -lt 100 ] || { echo 'Close did not stop the process' >&2; exit 1; }
wait "$pid"
pid=
expect 'luna: event close-requested window=0'
expect 'luna: close'
echo 'macOS widgets gallery end-to-end passed'
