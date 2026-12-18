#!/bin/sh
# End-to-end check of protocol v8 on GTK 3 with real X11 pointer and keyboard
# input from xdotool: a clickable / hoverable card with a button inside it, a
# clickable link, an input with a placeholder and Enter, a password input, and
# OpenExternal (never launched: LUNA_DISABLE_EXTERNAL_OPEN). Run under xvfb-run:
#   moon build tests/gtk_interact --target native
#   xvfb-run -a sh tests/gtk-interact.sh
set -eu
exe="${1:-_build/native/debug/build/tests/gtk_interact/gtk_interact.exe}"
log="$(mktemp)"
LUNA_DISABLE_EXTERNAL_OPEN=1 GTK_IM_MODULE=gtk-im-context-simple NO_AT_BRIDGE=1 "$exe" > "$log" 2>&1 &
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
absent() { # absent <description> <fixed string>
  if grep -qF -- "$2" "$log"; then echo "FAILED: $1" >&2; cat "$log" >&2; exit 1; fi
  echo "ok: $1"
}
count() { grep -cF -- "$1" "$log" || true; }
frame() {
  grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'
}
S="${GDK_SCALE:-1}"
# at <id> <dx> <dy>: X11 pixel of a point dx, dy logical px inside a node's frame.
at() {
  set -- $(frame "$1") "$2" "$3"
  echo "$(( ($1 + $5) * S )) $(( ($2 + $6) * S ))"
}
center() {
  set -- $(frame "$1")
  echo "$(( ($1 + $3 / 2) * S )) $(( ($2 + $4 / 2) * S ))"
}

i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name '^Luna Native$' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "${win:-}" ] || { echo 'window did not appear' >&2; cat "$log" >&2; exit 1; }
xdotool windowfocus "$win" || true

step 'mount: only the nodes that asked for it are interactive'
expect 'card opts in to click, double click, hover and press' 'luna: patch set-interactive id=2 flags=15'
expect 'link opts in through Runtime::on_click' 'luna: patch set-interactive id=5 flags=1'
absent 'the inner label tracks nothing' 'set-interactive id=3 '
absent 'the button tracks nothing' 'set-interactive id=4 '
expect 'placeholder mounted' 'luna: patch set-placeholder id=6 text="Search..."'
expect 'password mounted' 'luna: patch set-password id=7 password=true'
expect 'frames placed' 'luna: frame id=7 '

step 'hover: entering the card paints the hover look, moving onto the button inside keeps it'
xdotool mousemove --window "$win" 500 500 || true
xdotool mousemove --window "$win" $(at 2 200 95)
expect 'pointer enters the card' 'luna: event pointer-entered id=2'
expect 'hover look is one set-visual' 'luna: patch set-visual id=2 color=- bg=#ff0000 '
v0=$(count 'luna: patch set-visual id=2 ')
xdotool mousemove --window "$win" $(center 4)
sleep 0.4
absent 'moving onto the inner button does not leave the card' 'luna: event pointer-exited id=2'
[ "$(count 'luna: patch set-visual id=2 ')" = "$v0" ] || { echo 'FAILED: the look changed while the pointer stayed on the card' >&2; cat "$log" >&2; exit 1; }
echo 'ok: no look change while moving inside the card'

step 'click on the button inside the card: the button gets it, the card does not'
xdotool click 1
expect 'the button is pressed' 'luna: event pressed id=4'
sleep 0.3
absent 'the card did not see the click of its child' 'luna: event clicked id=2'

step 'click, press look and double click on the card itself'
xdotool mousemove --window "$win" $(at 2 200 95)
sleep 0.2
xdotool mousedown 1
expect 'pointer goes down on the card' 'luna: event pointer-down id=2'
expect 'pressed look' 'luna: patch set-visual id=2 color=- bg=#0000ff '
xdotool mouseup 1
expect 'pointer comes up' 'luna: event pointer-up id=2'
expect 'a click' 'luna: event clicked id=2'
expect 'the pressed look gives way to the hover look' 'luna: patch set-visual id=2 color=- bg=#ff0000 ' 2
expect 'the app reacted to the click' 'luna: patch set-text id=3 text="clicks: 1"'
xdotool click --repeat 2 --delay 60 1
expect 'a double click' 'luna: event double-clicked id=2'
sleep 0.3
n=$(count 'luna: event clicked id=2')
[ "$n" = 2 ] || { echo "FAILED: expected 2 clicks (1 + the first of the double), got $n" >&2; cat "$log" >&2; exit 1; }
echo 'ok: the second click of a double click is a DoubleClicked, not another Clicked'

step 'click on the label inside the card (a label has no window of its own)'
xdotool mousemove --window "$win" $(center 3)
xdotool click 1
expect 'the card receives the click through its label' 'luna: event clicked id=2' 3

step 'leave: the base look comes back'
xdotool mousemove --window "$win" $(center 5)
expect 'pointer leaves the card' 'luna: event pointer-exited id=2'
expect 'base look restored' 'luna: patch set-visual id=2 color=- bg=#ffffff ' 
absent 'no view re-evaluation was needed: layout never moved the card' 'luna: frame id=2 x=-'

step 'the link label opens a URL through OpenExternal'
xdotool click 1
expect 'link click reaches core' 'luna: event clicked id=5'
expect 'OpenExternal is sent' 'luna: patch open-external target="https://example.com/docs?a=1"'

step 'input: placeholder, typing, Enter'
xdotool mousemove --window "$win" $(center 6) click 1
sleep 0.3
xdotool type --delay 40 'moon'
expect 'typing reaches core' 'luna: event text-changed id=6 text="moon"'
xdotool key Return
expect 'Enter in a single-line input is Submitted' 'luna: event submitted id=6'
expect 'the handler asked to open a local path' 'luna: patch open-external target="/tmp/luna-interact.txt"'

step 'password input still reports the typed text'
xdotool mousemove --window "$win" $(center 7) click 1
sleep 0.3
xdotool type --delay 40 'pw'
expect 'password text reaches core' 'luna: event text-changed id=7 text="pw"'
xdotool key Return
expect 'Enter in the password input is Submitted' 'luna: event submitted id=7'

step 'close'
python3 tests/x11-close.py "$win"
wait "$pid"
trap - EXIT HUP INT TERM
rm -f "$log"
echo 'GTK interaction end-to-end passed'
