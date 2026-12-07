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
expect 'luna: patch create id=2 parent=1 index=0 kind=label text="Count: 0"'
osascript -e "$script" -e 'set position of window 1 to {100, 100}' -e 'set size of window 1 to {600, 428}' -e 'end tell' >/dev/null
expect 'luna: event resized'

echo '== native frames follow the traced layout (AppKit measured the text)'
expect 'luna: scale '
tf() { grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'; }
ax() { osascript -e "$script" -e "get {position, size} of button \"$1\" of window 1" -e 'end tell' | tr ',' ' '; }
near() { d=$(( $1 - $2 )); [ "$d" -ge -2 ] && [ "$d" -le 2 ]; }
i=0
while :; do
  set -- $(ax Increment); ipx=$1; ipy=$2; iw=$3; ih=$4
  set -- $(ax Reset); rpx=$1; rpy=$2; rw=$3; rh=$4
  set -- $(tf 3); ix=$1; iy=$2; tw=$3; th=$4
  set -- $(tf 7); rx=$1; ry=$2; rtw=$3; rth=$4
  # AppKit reports a bezeled button's accessibility frame 1 point larger on
  # each side than the frame the host set, so sizes may differ by up to 2.
  if near "$iw" "$tw" && near "$ih" "$th" && near "$rw" "$rtw" && near "$rh" "$rth" &&
     [ $((rpx - ipx)) -eq $((rx - ix)) ] && [ $((rpy - ipy)) -eq $((ry - iy)) ]; then break; fi
  i=$((i+1)); [ "$i" -lt 50 ] || { echo "FAILED: native buttons ($iw x $ih at $ipx,$ipy; $rw x $rh at $rpx,$rpy) differ from the trace ($tw x $th at $ix,$iy; $rtw x $rth at $rx,$ry)" >&2; cat "$log" >&2; exit 1; }
  sleep 0.1
done
echo "ok: button frames equal the traced layout ($tw x $th, then $rtw x $rth)"
[ "$th" -gt 10 ] || { echo 'FAILED: measured button height looks empty' >&2; exit 1; }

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

echo '== close'
osascript -e "$script" -e 'click (first button of window 1 whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 100 ]; do i=$((i+1)); sleep 0.1; done
[ "$i" -lt 100 ] || { echo 'Close did not stop the process' >&2; exit 1; }
wait "$pid"
pid=
expect 'luna: event closed'
echo 'macOS app end-to-end passed'
