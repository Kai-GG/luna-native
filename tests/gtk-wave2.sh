#!/bin/sh
# End-to-end check of Wave 2A on GTK 3 with real X11 input from xdotool: the TSX
# app of tests/gtk_wave2 (a card with hover / pressed looks, a resizable
# SplitPane, Tabs and a VirtualList of 1,500 rows). Run under xvfb-run:
#   moon build tests/gtk_wave2 --target native
#   xvfb-run -a sh tests/gtk-wave2.sh
# The point: only a window of the list is ever a native widget, however far it
# is scrolled (wheel or ScrollTo), the divider drags the panes in real time, and
# every change arrives as small patches (the root is never re-created).
set -eu
exe="${1:-_build/native/debug/build/tests/gtk_wave2/gtk_wave2.exe}"
log="$(mktemp)"
GTK_IM_MODULE=gtk-im-context-simple NO_AT_BRIDGE=1 "$exe" > "$log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -f "$log"' EXIT HUP INT TERM

step() { echo "== $*"; }
fail() { echo "FAILED: $1" >&2; if [ -n "${LUNA_QUIET_FAIL:-}" ]; then grep -E "scroll|event |set-text" "$log" | tail -n 40 >&2; else cat "$log" >&2; fi; exit 1; }
expect() { # expect <description> <fixed string> [count]
  want="${3:-1}"
  i=0
  while [ "$i" -lt 80 ]; do
    got=$(grep -cF -- "$2" "$log" || true)
    [ "$got" -ge "$want" ] && { echo "ok: $1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  fail "$1 (wanted $want x '$2')"
}
expect_re() { # expect_re <description> <extended regex>
  i=0
  while [ "$i" -lt 80 ]; do
    grep -qE -- "$2" "$log" && { echo "ok: $1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  fail "$1 (no line matching '$2')"
}
absent() { # absent <description> <fixed string>
  if grep -qF -- "$2" "$log"; then fail "$1"; fi
  echo "ok: $1"
}
count() { grep -cF -- "$1" "$log" || true; }
count_re() { grep -cE -- "$1" "$log" || true; }
id_of() { grep '^ids ' "$log" | head -n 1 | tr ' ' '\n' | sed -n "s/^$1=//p"; }
frame() { # frame <id>: "x y w h" of the last frame line for that id
  grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'
}
S="${GDK_SCALE:-1}"
center() {
  set -- $(frame "$1")
  echo "$(( ($1 + $3 / 2) * S )) $(( ($2 + $4 / 2) * S ))"
}
width() { set -- $(frame "$1"); echo "$3"; }
# native widgets of dynamic (runtime-ID) nodes that are alive: creates minus removes
live() {
  c=$(count_re 'patch create id=1[0-9]{9} ')
  r=$(count_re 'patch remove id=1[0-9]{9}')
  echo $((c - r))
}

i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name '^Luna Wave2$' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "${win:-}" ] || fail 'window did not appear'
xdotool windowfocus "$win" || true
expect 'ids announced' 'ids card='
card=$(id_of card); split=$(id_of split); tabs=$(id_of tabs); jump=$(id_of jump); list=$(id_of list)
first=$((split + 1)); divider=$((split + 2)); second=$((split + 3))
tab1=$((tabs + 3)); tab2=$((tabs + 5))
inner=$((list + 1))

step 'mount: a window of the list, the divider drags, the card hovers'
expect_re 'row 0 is mounted' 'kind=label text="0: row 0"'
expect "the list's scrolled extent is all 1,500 rows" "luna: frame id=$list "
grep -F "luna: frame id=$list " "$log" | tail -n 1 | grep -qF 'content=624x36000' || fail 'extent is not 1500 * 24 = 36000'
echo 'ok: content height is 36000 for 1,500 rows of 24px'
expect 'the divider asks for press and drag' "luna: patch set-interactive id=$divider flags=30"
expect 'the divider shows a resize cursor' "luna: patch set-cursor id=$divider cursor=\"ew-resize\""
expect 'the card asks for click, hover and press' "luna: patch set-interactive id=$card flags=13"
sleep 1
n=$(live)
[ "$n" -ge 5 ] && [ "$n" -le 60 ] || fail "expected between 5 and 60 live dynamic nodes after mount, got $n"
echo "ok: $n live dynamic nodes after mount (not 1,500)"

step 'hover and click the card: incremental looks and text'
xdotool mousemove --window "$win" 500 500 || true
xdotool mousemove --window "$win" $(center "$card")
expect "hover look" "luna: patch set-visual id=$card color=- bg=#dde8ff "
xdotool click 1
expect 'the click reaches the TSX handler' "luna: patch set-text id=$((card + 1)) text=\"clicks 1 ratio 0.5\""

step 'wheel scrolling moves the window of rows'
xdotool mousemove --window "$win" $(center "$inner" 2>/dev/null || echo 300 300)
c0=$(count_re 'patch create id=1[0-9]{9} ')
xdotool mousemove --window "$win" 300 $(( (224 + 100) * S ))
xdotool click --repeat 25 --delay 25 5
expect "the host reports the scroll offset" "luna: event scrolled id=$list "
expect_re 'rows past the first window were created' 'kind=label text="(2[8-9]|[3-9][0-9]|[0-9]{3,}): row '
expect_re 'rows that left the window were removed' 'patch remove id=1[0-9]{9}'
sleep 0.5
n=$(live)
[ "$n" -le 60 ] || fail "live dynamic nodes grew to $n while scrolling"
echo "ok: still $n live dynamic nodes after the wheel"

step 'ScrollTo (the Jump button): rows around 1,200 replace the rows around 0'
xdotool mousemove --window "$win" $(center "$jump")
xdotool click 1
expect "the app asked to scroll" "luna: patch scroll-to id=$list x=0 y=28800"
expect 'row 1200 is mounted' 'kind=label text="1200: row 1200"'
expect_re 'and a row just before it' 'kind=label text="119[0-9]: row 119'
sleep 0.5
n=$(live)
[ "$n" -le 60 ] || fail "live dynamic nodes grew to $n after the jump"
echo "ok: $n live dynamic nodes after the jump to row 1200"

step 'SplitPane: dragging the divider resizes the panes'
w0=$(width "$first")
set -- $(center "$divider")
dx0=$1; dy0=$2
xdotool mousemove --window "$win" "$dx0" "$dy0"
xdotool mousedown 1
expect "the press reaches the divider" "luna: event pointer-down id=$divider"
for d in 10 20 30 40 50 60; do xdotool mousemove --window "$win" $((dx0 + d * S)) "$dy0"; sleep 0.05; done
expect_re 'the drag is reported with an offset' "luna: event pointer-dragged id=$divider dx=(5[0-9]|60) dy=0"
sleep 0.4
xdotool mouseup 1
expect "the release reaches the divider" "luna: event pointer-up id=$divider"
sleep 0.3
w1=$(width "$first")
[ "$w1" -ge $((w0 + 55)) ] && [ "$w1" -le $((w0 + 65)) ] || fail "first pane went from $w0 to $w1 px, expected about +60"
echo "ok: first pane $w0 -> $w1 px (+60 dragged)"
expect_re 'the TSX handler got the new ratio' "set-text id=$((card + 1)) text=\"clicks 1 ratio 0\\.(5[5-9]|6)"
# every pane keeps its minimum: drag far to the left and far to the right
set -- $(center "$divider")
xdotool mousemove --window "$win" "$1" "$2"
xdotool mousedown 1
for d in 100 200 300 400 500; do xdotool mousemove --window "$win" -- $(( $1 - d * S )) "$2"; sleep 0.05; done
sleep 0.4
xdotool mouseup 1
sleep 0.4
wmin=$(width "$first")
[ "$wmin" -eq 80 ] || fail "the first pane should stop at minFirst=80, it is $wmin"
echo 'ok: minFirst stops the divider at 80 px'
set -- $(center "$divider")
xdotool mousemove --window "$win" "$1" "$2"
xdotool mousedown 1
for d in 100 200 300 400 500; do xdotool mousemove --window "$win" $(( $1 + d * S )) "$2"; sleep 0.05; done
sleep 0.4
xdotool mouseup 1
sleep 0.4
wsec=$(width "$second")
[ "$wsec" -eq 80 ] || fail "the second pane should stop at minSecond=80, it is $wsec"
echo 'ok: minSecond stops the divider at 80 px'

step 'Tabs: clicking a tab swaps the panel and moves the underline'
expect 'first panel mounted' 'kind=label text="one panel"'
xdotool mousemove --window "$win" $(center "$tab2")
xdotool click 1
expect 'second panel mounted' 'kind=label text="two panel"'
expect_re 'the underline moved to the second tab' "set-visual id=$tab2 .*border=#3c6edc/2"
expect_re 'and left the first one' "set-visual id=$tab1 .*border=-/0"
xdotool mousemove --window "$win" $(center "$tab1")
xdotool click 1
expect 'first panel again' 'kind=label text="one panel"' 2

step 'nothing was re-created: no whole-tree commit'
[ "$(count 'patch create id=1 parent=0')" = 1 ] || fail 'the root column was created more than once'
echo 'ok: the static skeleton was never re-created'

step 'close'
python3 tests/x11-close.py "$win"
wait "$pid"
trap - EXIT HUP INT TERM
rm -f "$log"
echo 'GTK Wave 2A end-to-end passed'
