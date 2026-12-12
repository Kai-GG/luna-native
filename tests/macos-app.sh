#!/bin/sh
# End-to-end check of the sample app on AppKit through Accessibility
# automation (System Events) and CGEvent keyboard input. The automation
# process needs Accessibility permission and an interactive user session. The
# script asserts on native control state and on the `luna: ...` trace the app
# prints with --trace.
#   moon build cmd/counter_macos --target native
#   sh tests/macos-app.sh "$(pwd)/_build/native/debug/build/cmd/counter_macos/counter_macos.exe"
set -eu
exe=${1:?Pass the absolute path to counter_macos.exe}
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/luna-app.XXXXXX")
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
# Best effort: an active input method can swallow keys; CI images may lack ABC.
"$tmp/input" source com.apple.keylayout.ABC || echo "warning: could not select the ABC layout" >&2
"$exe" --trace > "$log" 2>&1 &
pid=$!
i=0
while [ "$i" -lt 150 ]; do
  if osascript -e "tell application \"System Events\" to get name of window 1 of (first process whose unix id is $pid)" 2>/dev/null | grep -q 'Luna Native'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 150 ] || { echo 'Window unavailable; check Accessibility permissions' >&2; cat "$log" >&2; exit 1; }
script="tell application \"System Events\" to tell first process whose unix id is $pid"
expect 'luna: theme '
expect 'luna: patch set-icon window=0 size=16x16'
expect 'luna: patch set-menu window=0 menus=1'
expect 'luna: patch set-cursor id=3 cursor="pointer"'
expect 'luna: patch create id=2 parent=1 index=0 kind=label text="Count: 0"'
osascript -e "$script" -e 'set position of window 1 to {100, 100}' -e 'set size of window 1 to {600, 428}' -e 'end tell' >/dev/null
expect 'luna: event resized'

echo '== native frames follow the traced layout (AppKit measured the text)'
expect 'luna: scale '
tf() { grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'; }
ax() { osascript -e "$script" -e "get {position, size} of button \"$1\" of window 1" -e 'end tell' | tr ',' ' '; }
# macOS 15 reports push-button AXFrame inset by the visual bezel (~12x10 pt);
# macOS 26 reports within 2 pt. Check uniform bezel inset and exact relative layout.
near() { d=$(( $2 - $1 )); [ "$d" -ge -2 ] && [ "$d" -le 14 ]; }
i=0
while :; do
  set -- $(ax Increment); ipx=$1; ipy=$2; iw=$3; ih=$4
  set -- $(ax Reset); rpx=$1; rpy=$2; rw=$3; rh=$4
  set -- $(tf 3); ix=$1; iy=$2; tw=$3; th=$4
  set -- $(tf 7); rx=$1; ry=$2; rtw=$3; rth=$4
  if near "$iw" "$tw" && near "$ih" "$th" && near "$rw" "$rtw" && near "$rh" "$rth" &&
     [ $((tw - iw)) -eq $((rtw - rw)) ] && [ $((th - ih)) -eq $((rth - rh)) ] &&
     [ $((rpx - ipx)) -eq $((rx - ix)) ] && [ $((rpy - ipy)) -eq $((ry - iy)) ]; then break; fi
  i=$((i+1)); [ "$i" -lt 50 ] || { echo "FAILED: native buttons ($iw x $ih at $ipx,$ipy; $rw x $rh at $rpx,$rpy) differ from the trace ($tw x $th at $ix,$iy; $rtw x $rth at $rx,$ry)" >&2; cat "$log" >&2; exit 1; }
  sleep 0.1
done
echo "ok: button frames equal the traced layout ($tw x $th, then $rtw x $rth)"
[ "$th" -gt 10 ] || { echo 'FAILED: measured button height looks empty' >&2; exit 1; }
i=0
while [ "$i" -lt 40 ]; do
  set -- $(tf 17) $(tf 18) $(tf 19)
  if [ "$#" -eq 12 ] && [ "$2" -eq "$6" ] && [ "$6" -eq "${10}" ] && [ "$5" -eq $(( $1 + $3 + 6 )) ] && [ "$9" -eq $(( $5 + $7 + 6 )) ]; then break; fi
  i=$((i+1)); sleep 0.05
done
set -- $(tf 17) $(tf 18) $(tf 19)
[ "$#" -eq 12 ] && [ "$2" -eq "$6" ] && [ "$6" -eq "${10}" ] && [ "$5" -eq $(( $1 + $3 + 6 )) ] && [ "$9" -eq $(( $5 + $7 + 6 )) ] || { echo "FAILED: CSS Grid action bar frames misaligned ($*)" >&2; cat "$log" >&2; exit 1; }
echo "ok: CSS Grid action bar aligned (w=$3,$7,${11} gap=6)"

echo '== buttons'
osascript -e "$script" -e 'click button "Increment" of window 1' -e 'end tell' >/dev/null
expect 'luna: event pressed id=3'
expect 'luna: patch set-text id=2 text="Count: 1"'
osascript -e "$script" -e 'click button "Reset" of window 1' -e 'end tell' >/dev/null
expect 'luna: event pressed id=7'
expect 'luna: patch set-text id=2 text="Count: 0"'
texts=$(osascript -e "$script" -e 'get value of static texts of window 1' -e 'end tell')
case "$texts" in *'Count: 0'*) echo 'ok: native label shows Count: 0';; *) echo "native labels: $texts" >&2; exit 1;; esac

echo '== OS-level mouse click (CGEvent) on the Increment button'
set -- $(osascript -e "$script" -e 'get {position, size} of button "Increment" of window 1' -e 'end tell' | tr ',' ' ')
cx=$(( $1 + $3 / 2 )); cy=$(( $2 + $4 / 2 ))
osascript -e "$script" -e 'set frontmost to true' -e 'end tell' >/dev/null
sleep 0.5
"$tmp/input" click "$cx" "$cy"
expect 'luna: patch set-text id=2 text="Count: 1"' 2
echo 'ok: a CGEvent mouse click reached the button'
osascript -e "$script" -e 'click button "Reset" of window 1' -e 'end tell' >/dev/null

echo '== text input (AXPress does not focus a field: set AXFocused)'
osascript -e "$script" -e 'set frontmost to true' -e 'set focused of text field 1 of window 1 to true' -e 'end tell' >/dev/null
osascript -e "$script" -e 'keystroke "Luna"' -e 'end tell' >/dev/null
expect 'luna: event text-changed id=4 text="Luna"'
expect 'luna: patch set-text id=5 text="Hello, Luna!"'
uni=$(printf ' \344\275\240\345\245\275 \360\237\214\231')
"$tmp/input" type "$uni"
expect "luna: patch set-text id=5 text=\"Hello, Luna$uni!\""
if grep -qF 'luna: patch set-text id=4' "$log"; then echo 'FAILED: the edit was echoed back to the input' >&2; exit 1; fi
echo 'ok: edit not echoed back'

echo '== widgets: checkbox, toggle, textarea, shortcuts, focus traversal, scrolling'
ui() {
  role=$1; title=$2; shift 2
  cond="role of e is \"$role\""
  [ -z "$title" ] || cond="$cond and title of e is \"$title\""
  osascript -e "$script" -e 'set hit to false' -e 'set res to ""' \
    -e 'set els to entire contents of window 1' -e 'repeat with e in els' -e 'try' \
    -e "if $cond then" "$@" -e 'set hit to true' -e 'end if' -e 'on error m' -e 'log "ui error: " & m' -e 'end try' \
    -e 'if hit then exit repeat' -e 'end repeat' \
    -e 'if not hit then error "element not found"' -e 'res' -e 'end tell'
}
ui AXCheckBox Shout -e 'click e' >/dev/null
expect 'luna: event toggled id=9 checked=true'
expect 'luna: patch set-text id=5 text="HELLO, LUNA'
[ "$(ui AXCheckBox Shout -e 'set res to value of e')" = 1 ] || { echo 'FAILED: the native checkbox is not checked' >&2; exit 1; }
if grep -qF 'luna: patch set-checked id=9' "$log"; then echo 'FAILED: the checkbox state was echoed back' >&2; exit 1; fi
echo 'ok: checkbox toggles, state not echoed back'
ui AXCheckBox 'Lock counter' -e 'click e' >/dev/null
expect 'luna: event toggled id=10 checked=true'
expect 'luna: patch set-enabled id=3 enabled=false'
en=$(osascript -e "$script" -e 'get enabled of button "Increment" of window 1' -e 'end tell')
[ "$en" = false ] || { echo "FAILED: Increment is still enabled ($en)" >&2; exit 1; }
echo 'ok: the locked Increment button is disabled'
ui AXTextArea '' -e 'set focused of e to true' >/dev/null
expect 'luna: event focus-changed id=11 gained=true'
osascript -e "$script" -e 'keystroke "ab"' -e 'end tell' >/dev/null
expect 'luna: event text-changed id=11 text="ab"'
expect 'luna: patch set-text id=12 text="Notes length: 2"'
osascript -e "$script" -e 'key code 36' -e 'end tell' >/dev/null
expect 'luna: event key-pressed key="Enter" mods=0'
expect 'luna: event text-changed id=11 text="ab\n"'
expect 'luna: event selection-changed id=11 start=3 end=3'
echo 'ok: multi-line text, Enter, selection'
osascript -e "$script" -e 'key code 53' -e 'end tell' >/dev/null
expect 'luna: event key-pressed key="Escape" mods=0'
expect 'luna: patch focus id=4'
expect 'luna: event focus-changed id=4 gained=true'
osascript -e "$script" -e 'key code 48' -e 'end tell' >/dev/null
expect 'luna: event key-pressed key="Tab" mods=0'
expect 'luna: patch focus id=9'
osascript -e "$script" -e 'keystroke "r" using {command down}' -e 'end tell' >/dev/null
expect 'luna: event key-pressed key="r" mods=24'
echo 'ok: shortcuts, Escape and Tab reach the core and move focus'
osascript -e "$script" -e 'set size of window 1 to {400, 300}' -e 'end tell' >/dev/null
expect 'luna: viewport 400x'
sleep 0.5
set -- $(osascript -e "$script" -e 'get {position, size} of scroll area 1 of window 1' -e 'end tell' | tr ',' ' ')
"$tmp/input" scroll $(( $1 + 12 )) $(( $2 + 12 )) -40
expect 'luna: event scrolled id=8'
if grep -qF 'luna: patch scroll-to' "$log"; then echo 'FAILED: the scroll offset was echoed back' >&2; exit 1; fi
echo 'ok: a CGEvent scroll wheel scrolled the container'

echo '== desktop integration: native menu, clipboard, multi-window, title, alert dialog, close veto'
osascript -e "$script" -e 'set frontmost to true' -e 'click menu item "Reset Counter" of menu "Actions" of menu bar item "Actions" of menu bar 1' -e 'end tell' >/dev/null
expect 'luna: event menu-selected id=101'
osascript -e "$script" -e 'set frontmost to true' -e 'click menu item "Copy & Read Clipboard" of menu "Actions" of menu bar item "Actions" of menu bar 1' -e 'end tell' >/dev/null
expect 'luna: event menu-selected id=102'
expect 'luna: patch set-clipboard text="HELLO, LUNA'
expect 'luna: event clipboard-read tag=1 text="HELLO, LUNA'
echo 'ok: native menu and clipboard round-trip'

osascript -e "$script" -e 'set frontmost to true' -e 'click menu item "Toggle Inspector" of menu "Actions" of menu bar item "Actions" of menu bar 1' -e 'end tell' >/dev/null
expect 'luna: patch open-window id=1 title="Luna Inspector" size=280x180'
expect 'luna: frame id=22 '
i=0
while [ "$i" -lt 60 ]; do
  if osascript -e "$script" -e 'get name of every window' -e 'end tell' 2>/dev/null | grep -q 'Luna Inspector'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 60 ] || { echo 'FAILED: secondary window did not appear' >&2; cat "$log" >&2; exit 1; }
osascript -e "$script" -e 'click button "Increment from Inspector" of window "Luna Inspector"' -e 'end tell' >/dev/null
expect 'luna: event pressed id=22'
expect 'luna: patch set-text id=2 text="Count: 1"' 3
osascript -e "$script" -e 'click button "Rename Main" of window "Luna Inspector"' -e 'end tell' >/dev/null
expect 'luna: patch set-title window=0 title="Luna Native - Active"'
osascript -e "$script" -e 'get name of every window' -e 'end tell' | grep -q 'Luna Native - Active' || { echo 'FAILED: main window title did not update' >&2; exit 1; }
echo 'ok: secondary window updated shared count and renamed primary window'
osascript -e "$script" -e 'click (first button of window "Luna Inspector" whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
expect 'luna: event close-requested window=1'
expect 'luna: patch close-window id=1'
echo 'ok: secondary window closed cleanly'

osascript -e "$script" -e 'set frontmost to true' -e 'click menu item "Show Alert" of menu "Actions" of menu bar item "Actions" of menu bar 1' -e 'end tell' >/dev/null
expect 'luna: patch message-dialog tag=2'
sleep 0.4
osascript -e "$script" -e 'set frontmost to true' -e 'key code 36' -e 'end tell' >/dev/null
expect 'luna: event dialog-result tag=2 ok=true value=""'
echo 'ok: native NSAlert opened and accepted'

echo '== close veto and clean close'
ui AXCheckBox 'Confirm close' -e 'click e' >/dev/null
expect 'luna: event toggled id=14 checked=true'
osascript -e "$script" -e 'click (first button of window "Luna Native - Active" whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
expect 'luna: event close-requested window=0' 1
expect 'luna: patch set-text id=15 text="Close cancelled"'
kill -0 "$pid" || { echo 'FAILED: process exited despite cancel_close' >&2; exit 1; }
echo 'ok: first close was vetoed and window stayed open'
osascript -e "$script" -e 'click (first button of window "Luna Native - Active" whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 100 ]; do i=$((i+1)); sleep 0.1; done
[ "$i" -lt 100 ] || { echo 'Close did not stop the process' >&2; exit 1; }
wait "$pid"
pid=
expect 'luna: event close-requested window=0' 2
expect 'luna: close'
echo 'macOS app end-to-end passed'
