#!/bin/sh
# End-to-end check of v0.6.0 Wave 1A (protocol v10) on GTK 3 with real X11
# pointer and keyboard input from xdotool: keyboard focus on containers (click,
# Tab / Shift+Tab, a focus look, arrow keys that GTK does not steal), scoped
# shortcuts, a modal with a focus trap, a popover, a tooltip (overlay layers
# that never rebuild the view), a keyboard-resizable SplitPane and a second
# window with size limits, a start position, move events and an intercepted
# close. Run under xvfb-run:
#   moon build tests/gtk_wave1a --target native
#   xvfb-run -a sh tests/gtk-wave1a.sh
set -eu
exe="${1:-_build/native/debug/build/tests/gtk_wave1a/gtk_wave1a.exe}"
log="$(mktemp)"
GTK_IM_MODULE=gtk-im-context-simple NO_AT_BRIDGE=1 "$exe" > "$log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -f "$log"' EXIT HUP INT TERM

step() { echo "== $*"; }
fail() { echo "FAILED: $1" >&2; cat "$log" >&2; exit 1; }
expect() { # expect <description> <fixed string> [count]
  want="${3:-1}"
  i=0
  while [ "$i" -lt 60 ]; do
    got=$(grep -cF -- "$2" "$log" || true)
    [ "$got" -ge "$want" ] && { echo "ok: $1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  fail "$1 (wanted $want x '$2')"
}
absent() { # absent <description> <fixed string>
  if grep -qF -- "$2" "$log"; then fail "$1"; fi
  echo "ok: $1"
}
count() { grep -cF -- "$1" "$log" || true; }
frame() {
  grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'
}
S="${GDK_SCALE:-1}"
at() { set -- $(frame "$1") "$2" "$3"; echo "$(( ($1 + $5) * S )) $(( ($2 + $6) * S ))"; }
center() { set -- $(frame "$1"); echo "$(( ($1 + $3 / 2) * S )) $(( ($2 + $4 / 2) * S ))"; }
width() { set -- $(frame "$1"); echo "$3"; }
find_win() { # find_win <title regex>
  i=0
  while [ "$i" -lt 100 ]; do
    w=$(xdotool search --name "$1" 2>/dev/null | head -n 1 || true)
    [ -n "$w" ] && { echo "$w"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  return 1
}

win=$(find_win '^Wave 1A$') || fail 'window did not appear'
xdotool windowfocus "$win" || true
xdotool mousemove --window "$win" 440 400
sleep 0.3

step 'mount: focusable containers, overlay layers and the divider'
expect 'card A is focusable' 'luna: patch set-focusable id=10 focusable=true'
expect 'card B is focusable' 'luna: patch set-focusable id=12 focusable=true'
expect 'the SplitPane divider is focusable' 'luna: patch set-focusable id=22 focusable=true'
expect 'frames placed' 'luna: frame id=92 '
absent 'no overlay panel exists while the layers are closed' 'text="Dialog"'

step 'click on a card focuses it and shows the focus look'
xdotool mousemove --window "$win" $(at 10 100 16)
xdotool click 1
expect 'host reports focus' 'luna: event focus-changed id=10 gained=true'
expect 'core synthesizes Focused' 'mark: focused id=10'
expect 'focus look is one set-visual' 'luna: patch set-visual id=10 color=- bg=#ffc800 '

step 'arrow keys on a focused container reach core and are not taken by GTK'
xdotool key Down
expect 'the host reports the key' 'luna: event key-pressed key="ArrowDown" mods=0'
expect 'KeyDown goes to the focused node' 'mark: key-down id=10 key=ArrowDown mods=0'
expect 'the node-scoped binding ran' 'mark: card-a-down'
sleep 0.3
absent 'GTK did not move focus with the arrow' 'luna: event focus-changed id=12 gained=true'
xdotool key Return
expect 'Enter reaches the scoped binding' 'mark: card-a-enter'
xdotool key ctrl+k
expect 'a window shortcut runs when nothing node-scoped takes it' 'mark: win-k'

step 'Tab and Shift+Tab move focus in document order'
xdotool key Tab
expect 'Tab goes to card B' 'mark: focused id=12'
expect 'card A is blurred' 'mark: blurred id=10'
expect 'the focus look of card A is removed' 'luna: patch set-visual id=10 color=- bg=#e6e6e6 ' 2
xdotool key ISO_Left_Tab
expect 'Shift+Tab goes back to card A' 'mark: focused id=10' 2

step 'tooltip: the pointer resting on a container shows a bubble through the overlay layer'
c0=$(count 'luna: patch create id=1 ')
xdotool mousemove --window "$win" $(center 16)
expect 'a host timer is armed' 'luna: patch set-timer tag='
expect 'the timer fires' 'luna: event timer-fired tag='
expect 'the bubble is created' 'text="A tooltip"'
xdotool click 1
expect 'the click reaches the target below the transparent layer' 'mark: hover-clicked'
expect 'the bubble is removed again' 'luna: patch remove id=' 1

step 'popover: opens with autofocus, Escape closes it'
xdotool mousemove --window "$win" $(center 15)
xdotool click 1
expect 'the popover content is created' 'text="Item 1"'
expect 'the first item takes focus' 'mark: focused id=61'
xdotool key Escape
expect 'Escape closes the popover' 'mark: popover-closed'
sleep 0.3

step 'modal: a focus trap, suspended window shortcuts, backdrop takes the click'
xdotool mousemove --window "$win" $(center 14)
xdotool click 1
expect 'the dialog is created' 'text="Dialog"'
expect 'focus moves into the dialog' 'mark: focused id=52'
xdotool key Tab
expect 'Tab stays inside the dialog' 'mark: focused id=53'
xdotool key Tab
expect 'and wraps around' 'mark: focused id=52' 2
k0=$(count 'mark: win-k')
xdotool key ctrl+k
sleep 0.4
[ "$(count 'mark: win-k')" = "$k0" ] || fail 'a window shortcut ran while the modal was open'
echo 'ok: window shortcuts are suspended while the modal is open'
g0=$(count 'luna: event focus-changed id=10 gained=true')
xdotool mousemove --window "$win" $(center 10)
xdotool click 1
expect 'a click on the backdrop closes the modal' 'mark: modal-closed'
sleep 0.3
[ "$(count 'luna: event focus-changed id=10 gained=true')" = "$g0" ] || fail 'the click went through the modal to the card below'
echo 'ok: the backdrop took the click'
expect 'focus returns to the opener' 'mark: focused id=14'

step 'SplitPane: the divider takes focus and the arrows resize'
w0=$(width 21)
xdotool mousemove --window "$win" $(center 22)
xdotool click 1
expect 'the divider has focus' 'mark: focused id=22'
xdotool key Right
i=0; while [ "$(width 21)" -le "$w0" ] && [ "$i" -lt 50 ]; do i=$((i+1)); sleep 0.1; done
[ "$(width 21)" -eq $((w0 + 16)) ] || fail "Right should widen the first pane by 16 (was $w0, is $(width 21))"
echo 'ok: ArrowRight moves the divider by one step'
xdotool key shift+Right
i=0; while [ "$(width 21)" -le $((w0 + 16)) ] && [ "$i" -lt 50 ]; do i=$((i+1)); sleep 0.1; done
[ "$(width 21)" -eq $((w0 + 16 + 64)) ] || fail "Shift+Right should add 64 (is $(width 21))"
echo 'ok: Shift+ArrowRight moves it by a large step'

step 'a second window: limits, start position, move and resize events, intercepted close'
xdotool mousemove --window "$win" $(center 17)
xdotool click 1
expect 'the window is opened' 'luna: patch open-window id=7 title="Second" size=300x180'
expect 'size limits are sent' 'luna: patch set-window-constraints window=7 min=240x140 max=640x480'
expect 'the start position is sent' 'luna: patch set-window-position window=7 x=50 y=60'
win2=$(find_win '^Second$') || fail 'the second window did not appear'
hints=$(xprop -id "$win2" WM_NORMAL_HINTS 2>/dev/null || true)
echo "$hints" | grep -q 'minimum size: 240 by 140' || fail "WM_NORMAL_HINTS has no minimum size: $hints"
echo "$hints" | grep -q 'maximum size: 640 by 480' || fail "WM_NORMAL_HINTS has no maximum size: $hints"
echo 'ok: the window manager hints carry the limits'
ox=$(xwininfo -id "$win2" | sed -n 's/.*Absolute upper-left X: *//p')
[ "$ox" = 50 ] || fail "the second window is at x=$ox, wanted 50"
echo 'ok: the window opened at the requested position'
xdotool windowmove "$win2" 120 130
expect 'a move is reported' 'luna: event window-moved window=7 x=120 y=130'
expect 'the geometry event follows' 'mark: window-geometry window=7 x=120 y=130 '
xdotool windowsize "$win2" 320 200
expect 'a resize is reported with the new geometry' 'mark: window-geometry window=7 x=120 y=130 size=320x200'
python3 tests/x11-close.py "$win2"
expect 'the close request reaches the app' 'luna: event close-requested window=7'
expect 'the app intercepted it' 'mark: close-intercepted'
sleep 0.4
absent 'the window is still there' 'luna: patch close-window id=7'
python3 tests/x11-close.py "$win2"
expect 'the second request closes it' 'luna: patch close-window id=7'

step 'overlays never rebuilt the view'
n=$(count 'luna: patch create id=1 ')
[ "$n" = "$c0" ] || fail "the root was re-created ($c0 -> $n): an overlay forced a full commit"
echo 'ok: the view was never re-created'

step 'close'
python3 tests/x11-close.py "$win"
wait "$pid"
trap - EXIT HUP INT TERM
rm -f "$log"
echo 'GTK Wave 1A end-to-end passed'
