#!/bin/sh
# End-to-end check of the sample app on GTK 3 with real X11 input from
# xdotool. Run under xvfb-run or an existing X11 display:
#   moon build cmd/counter --target native
#   xvfb-run -a sh tests/gtk-app.sh
# The app prints a `luna: ...` trace (--trace); the script asserts on it.
# Positions come from the trace's frames, so the test follows the native text
# metrics. With GDK_SCALE=2 the window is HiDPI: logical frames are doubled
# into X11 pixels for xdotool and the app must report `luna: scale 200`.
set -eu
S="${GDK_SCALE:-1}"
exe="${1:-_build/native/debug/build/cmd/counter/counter.exe}"
log="$(mktemp)"
GTK_IM_MODULE=gtk-im-context-simple NO_AT_BRIDGE=1 "$exe" --trace > "$log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -f "$log"' EXIT HUP INT TERM

step() { echo "== $*"; }
expect() { # expect <description> <fixed string> [count]
  want="${3:-1}"
  i=0
  while [ "$i" -lt 60 ]; do
    got=$(grep -cF -- "$2" "$log" || true)
    [ "$got" -ge "$want" ] && { echo "ok: $1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  echo "FAILED: $1 (wanted $want x '$2')" >&2
  cat "$log" >&2
  exit 1
}

# frame <id>: "x y w h" (logical pixels) of the last frame line for that id.
frame() {
  grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'
}
viewport_h() {
  grep -F "luna: viewport " "$log" | tail -n 1 | sed -E 's/.* viewport [0-9]+x([0-9]+).*/\1/'
}
# Height of the GtkMenuBar above the layout surface in X11 pixels.
menubar_px() {
  wh=$(xwininfo -id "$win" | awk '/Height:/ {print $2}')
  vh=$(viewport_h)
  off=$(( wh - vh * S ))
  [ "$off" -ge 0 ] && echo "$off" || echo 0
}
# center <id>: X11 pixel coordinates of the center of an element in window 0.
center() {
  set -- $(frame "$1")
  mo=$(menubar_px)
  echo "$(( ($1 + $3 / 2) * S )) $(( ($2 + $4 / 2) * S + mo ))"
}
# sub_center <id>: X11 pixel coordinates of an element in secondary window 1 (no menu bar).
sub_center() {
  set -- $(frame "$1")
  echo "$(( ($1 + $3 / 2) * S )) $(( ($2 + $4 / 2) * S ))"
}
# inside <id>: X11 pixel center of an element in the scroll area (id 8), clamped
# to the visible scroll viewport (valid at scroll offset 0).
inside() {
  set -- $(frame 8) $(frame "$1")
  mo=$(menubar_px)
  cy=$(( $6 + $8 / 2 ))
  [ "$cy" -ge "$4" ] && cy=$(( $4 - 6 ))
  echo "$(( ($1 + $5 + $7 / 2) * S )) $(( ($2 + cy) * S + mo ))"
}
absent() { # absent <description> <fixed string>
  if grep -qF -- "$2" "$log"; then echo "FAILED: $1" >&2; cat "$log" >&2; exit 1; fi
  echo "ok: $1"
}
# Open the "Actions" menu in window 0 and pick the N-th (1-based, excluding separators) item.
pick_menu() {
  n="$1"
  mo=$(menubar_px)
  my=$(( mo > 4 ? mo / 2 : 10 * S ))
  xdotool windowfocus --sync "$win" || true
  xdotool mousemove --window "$win" $(( 24 * S )) "$my" click 1
  sleep 0.2
  k=0
  while [ "$k" -lt "$n" ]; do
    xdotool key Down
    sleep 0.08
    k=$((k+1))
  done
  xdotool key Return
}

i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name '^Luna Native$' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "${win:-}" ] || { echo 'window did not appear' >&2; cat "$log" >&2; exit 1; }
xdotool windowfocus "$win" || true

step 'mount'
expect 'first batch mounted' 'luna: patch create id=1 parent=0 index=0 kind=column'
expect 'count label mounted' 'luna: patch create id=2 parent=1 index=0 kind=label text="Count: 0"'
expect 'input mounted' 'luna: patch create id=4 parent=1 index=2 kind=input'
expect 'icon applied' 'luna: patch set-icon window=0 size=16x16'
absent 'no size patch when the app declares none' 'set-window-size'
eval "$(xdotool getwindowgeometry --shell "$win")"
[ "$WIDTH" = "$((360 * S))" ] && [ "$HEIGHT" = "$((240 * S))" ] || { echo "FAILED: default window is ${WIDTH}x${HEIGHT}, wanted $((360 * S))x$((240 * S))" >&2; exit 1; }
echo 'ok: undeclared size keeps the 360x240 default'
expect 'menu bar applied' 'luna: patch set-menu window=0 menus=1'
expect 'pointer cursor applied' 'luna: patch set-cursor id=3 cursor="pointer"'
if [ -n "${EXPECT_THEME:-}" ]; then
  expect "theme reported ($EXPECT_THEME)" "luna: theme $EXPECT_THEME"
else
  expect 'theme reported' 'luna: theme '
fi
expect 'scale reported' "luna: scale $((S * 100))"
expect 'frames placed' 'luna: frame id=3 '
[ "$(set -- $(frame 2); echo "$4")" -gt 8 ] || { echo 'FAILED: label has no measured height' >&2; cat "$log" >&2; exit 1; }
echo "ok: label height $(set -- $(frame 2); echo "$4") logical px (menubar $(menubar_px) px)"

step 'mouse: click Increment twice, then Reset'
xdotool mousemove --window "$win" $(center 3) click 1
expect 'increment reaches core' 'luna: event pressed id=3'
expect 'core answers with one SetText' 'luna: patch set-text id=2 text="Count: 1"'
xdotool mousemove --window "$win" $(center 3) click 1
expect 'second increment' 'luna: patch set-text id=2 text="Count: 2"'
xdotool mousemove --window "$win" $(center 7) click 1
expect 'reset reaches core' 'luna: event pressed id=7'
expect 'count back to zero' 'luna: patch set-text id=2 text="Count: 0"'

step 'keyboard: type into the input'
xdotool mousemove --window "$win" $(center 4) click 1
sleep 0.3
xdotool type --delay 40 'Luna'
expect 'typing reaches core as snapshots' 'luna: event text-changed id=4 text="Luna"'
expect 'greeting follows the input' 'luna: patch set-text id=5 text="Hello, Luna!"'
absent 'edit not echoed back' 'luna: patch set-text id=4'

step 'widgets: checkbox, toggle, disabled button'
expect 'scroll area mounted' 'luna: patch create id=8 parent=1 index=4 kind=scroll'
expect 'scroll content is larger than the scroll area' ' content='
xdotool mousemove --window "$win" $(inside 9) click 1
expect 'checkbox toggles' 'luna: event toggled id=9 checked=true'
expect 'shout upper-cases the greeting' 'luna: patch set-text id=5 text="HELLO, LUNA!"'
absent 'the checkbox state is not echoed back' 'luna: patch set-checked id=9'
xdotool mousemove --window "$win" $(inside 10) click 1
expect 'toggle toggles' 'luna: event toggled id=10 checked=true'
expect 'lock disables Increment' 'luna: patch set-enabled id=3 enabled=false'
before=$(grep -cF 'luna: event pressed id=3' "$log" || true)
xdotool mousemove --window "$win" $(center 3) click 1
sleep 0.5
[ "$(grep -cF 'luna: event pressed id=3' "$log" || true)" = "$before" ] || { echo 'FAILED: a disabled button was pressed' >&2; exit 1; }
echo 'ok: disabled button ignores clicks'

step 'keyboard: shortcuts and focus traversal'
xdotool key ctrl+r
expect 'Ctrl+R reaches core with the primary modifier' 'luna: event key-pressed key="r" mods=18'
xdotool key Escape
expect 'Escape reaches core' 'luna: event key-pressed key="Escape" mods=0'
expect 'core moves focus to the name input' 'luna: patch focus id=4'
expect 'host reports the focus' 'luna: event focus-changed id=4 gained=true'
xdotool key Tab
expect 'Tab reaches core' 'luna: event key-pressed key="Tab" mods=0'
expect 'Tab skips the disabled button and lands on the checkbox' 'luna: patch focus id=9'
xdotool key --delay 150 Tab Tab
expect 'Tab reaches the notes textarea' 'luna: patch focus id=11'
xdotool type --delay 40 'ab'
expect 'textarea text reaches core' 'luna: event text-changed id=11 text="ab"'
xdotool key Return
expect 'Enter inserts a line break' 'luna: event text-changed id=11 text="ab\n"'
expect 'derived label follows the textarea' 'luna: patch set-text id=12 text="Notes length: 3"'
expect 'selection is reported' 'luna: event selection-changed id=11 start=3 end=3'
# Input-method composition: GTK's built-in compose table turns dead_acute + a
# into an accented a, reporting the pending dead key as preedit text.
xdotool key dead_acute
expect 'composition starts with the dead key' 'luna: event composition id=11 text="´"'
xdotool key a
expect 'composition ends' 'luna: event composition id=11 text=""'
expect 'the composed character is committed' 'luna: event text-changed id=11 text="ab\ná"'

step 'scroll the settings area with the wheel'
xdotool mousemove --window "$win" $(center 8) click --repeat 3 --delay 100 5
expect 'scroll offset reaches core' 'luna: event scrolled id=8'
absent 'the scroll offset is not echoed back' 'luna: patch scroll-to'

step 'resize'
xdotool windowsize "$win" 600 400
expect 'resize event' 'luna: event resized'
expect 'frames follow the viewport width' "luna: frame id=1 x=0 y=0 w=$((600 / S)) "
i=0
while [ "$i" -lt 40 ]; do
  set -- $(frame 17) $(frame 18) $(frame 19)
  if [ "$#" -eq 12 ] && [ "$2" -eq "$6" ] && [ "$6" -eq "${10}" ] && [ "$5" -eq $(( $1 + $3 + 6 )) ] && [ "$9" -eq $(( $5 + $7 + 6 )) ]; then break; fi
  i=$((i+1)); sleep 0.05
done
set -- $(frame 17) $(frame 18) $(frame 19)
[ "$#" -eq 12 ] && [ "$2" -eq "$6" ] && [ "$6" -eq "${10}" ] && [ "$5" -eq $(( $1 + $3 + 6 )) ] && [ "$9" -eq $(( $5 + $7 + 6 )) ] || { echo "FAILED: CSS Grid action bar frames misaligned ($*)" >&2; cat "$log" >&2; exit 1; }
echo "ok: CSS Grid action bar aligned (w=$3,$7,${11} gap=6)"

step 'desktop integration: native menu, clipboard, multi-window, title, dialogs, close veto'
# Menu item 1 (Reset Counter)
pick_menu 1
expect 'menu item Reset Counter activated' 'luna: event menu-selected id=101'
# Menu item 2 (Copy & Read Clipboard)
pick_menu 2
expect 'menu item Clipboard activated' 'luna: event menu-selected id=102'
expect 'clipboard written' 'luna: patch set-clipboard text="HELLO, LUNA!"'
expect 'clipboard read back' 'luna: event clipboard-read tag=1 text="HELLO, LUNA!"'
expect 'status reflects clipboard' 'luna: patch set-text id=15 text="Clipboard: HELLO, LUNA!"'
# Menu item 3 (Toggle Inspector -> secondary window 1)
pick_menu 3
expect 'secondary window opened' 'luna: patch open-window id=1 title="Luna Inspector" size=280x180'
expect 'secondary window frames placed' 'luna: frame id=22 '
i=0
sub=
while [ "$i" -lt 60 ]; do
  sub=$(xdotool search --name '^Luna Inspector$' 2>/dev/null | head -n 1 || true)
  [ -n "$sub" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "$sub" ] || { echo 'secondary window did not appear' >&2; cat "$log" >&2; exit 1; }
xdotool windowfocus --sync "$sub" || true
xdotool mousemove --window "$sub" $(sub_center 22) click 1
expect 'button in secondary window increments count' 'luna: event pressed id=22'
expect 'primary window updates from secondary window' 'luna: patch set-text id=2 text="Count: 1"'
xdotool mousemove --window "$sub" $(sub_center 23) click 1
expect 'rename title patch sent' 'luna: patch set-title window=0 title="Luna Native - Active"'
sleep 0.2
got_title=$(xdotool getwindowname "$win")
[ "$got_title" = "Luna Native - Active" ] || { echo "FAILED: window title is '$got_title'" >&2; exit 1; }
echo "ok: native window title updated to '$got_title'"
python3 "$(dirname "$0")/x11-close.py" "$sub"
expect 'secondary window close requested' 'luna: event close-requested window=1'
expect 'secondary window closed cleanly' 'luna: patch close-window id=1'

# Native message alert dialog (menu item 4)
pick_menu 4
expect 'message dialog requested' 'luna: patch message-dialog tag=2'
i=0
dlg=
while [ "$i" -lt 60 ]; do
  dlg=$(xdotool search --name '^Luna Alert$' 2>/dev/null | head -n 1 || true)
  [ -n "$dlg" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "$dlg" ] || { echo 'message dialog did not appear' >&2; cat "$log" >&2; exit 1; }
xdotool windowfocus --sync "$dlg" || true
xdotool key Return
expect 'message dialog accepted' 'luna: event dialog-result tag=2 ok=true value=""'

# Native save-file dialog (menu item 5), dismissed with Escape
pick_menu 5
expect 'save dialog requested' 'luna: patch save-file-dialog tag=3'
i=0
sdlg=
while [ "$i" -lt 60 ]; do
  sdlg=$(xdotool search --name '^Save Notes$' 2>/dev/null | head -n 1 || true)
  [ -n "$sdlg" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "$sdlg" ] || { echo 'save dialog did not appear' >&2; cat "$log" >&2; exit 1; }
xdotool windowfocus --sync "$sdlg" || true
xdotool key Escape
expect 'save dialog cancelled cleanly' 'luna: event dialog-result tag=3 ok=false value=""'

step 'close veto and clean close'
# Focus name input (Esc), then Tab to Confirm close (4 -> 9 -> 10 -> 11 -> 14), toggle with Space
xdotool windowfocus --sync "$win" || true
xdotool key Escape
expect 'refocused name input' 'luna: event focus-changed id=4 gained=true' 2
xdotool key --delay 150 Tab Tab Tab Tab # one Tab per core round trip (a faster Tab races the focus events of the previous one)
expect 'focused Confirm close checkbox' 'luna: event focus-changed id=14 gained=true'
xdotool key space
expect 'Confirm close checked' 'luna: event toggled id=14 checked=true'
python3 "$(dirname "$0")/x11-close.py" "$win"
expect 'first close requested' 'luna: event close-requested window=0' 1
expect 'close vetoed by app' 'luna: patch set-text id=15 text="Close cancelled"'
kill -0 "$pid" || { echo 'FAILED: process exited despite cancel_close' >&2; exit 1; }
echo 'ok: first close was vetoed and window stayed open'
python3 "$(dirname "$0")/x11-close.py" "$win"
wait "$pid" || true
trap - EXIT HUP INT TERM
expect 'second close requested' 'luna: event close-requested window=0' 2
expect 'host closed' 'luna: close'
rm -f "$log"
echo 'GTK app end-to-end passed'
# The workflow runs this script once; repeat it on a HiDPI dark display so both
# the scale=200 and dark-theme paths are covered too (set LUNA_SKIP_HIDPI=1 to skip).
if [ -z "${GDK_SCALE:-}" ] && [ "${LUNA_SKIP_HIDPI:-0}" != 1 ]; then
  echo '== HiDPI + dark theme pass (GDK_SCALE=2 GTK_THEME=Adwaita:dark)'
  GDK_SCALE=2 GTK_THEME=Adwaita:dark EXPECT_THEME=dark sh "$0" "$exe"
fi
