#!/bin/sh
# End-to-end check of the TSX todo example (examples/tsx_todo, compiled from
# app.luna.tsx by luna-tsx) on GTK 3 with real X11 input from xdotool. Run
# under xvfb-run or an existing X11 display:
#   moon build cmd/tsx_todo --target native
#   xvfb-run -a sh tests/gtk-tsx.sh
# The app prints a `luna: ...` trace (--trace) plus its own `todos: ...` effect
# line; the script asserts on both. The point of the test is that every UI
# change arrives as small patches (set-text, create row, ...) and the static
# skeleton is never re-created.
set -eu
exe="${1:-_build/native/debug/build/cmd/tsx_todo/tsx_todo.exe}"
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
absent() { # absent <description> <fixed string>
  if grep -qF -- "$2" "$log"; then echo "FAILED: $1" >&2; cat "$log" >&2; exit 1; fi
  echo "ok: $1"
}
frame() { # frame <id>: "x y w h" of the last frame line for that id
  grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'
}
viewport_h() {
  grep -F "luna: viewport " "$log" | tail -n 1 | sed -E 's/.* viewport [0-9]+x([0-9]+).*/\1/'
}
menubar_px() { # height of the GtkMenuBar above the layout surface
  wh=$(xwininfo -id "$win" | awk '/Height:/ {print $2}')
  off=$(( wh - $(viewport_h) ))
  [ "$off" -ge 0 ] && echo "$off" || echo 0
}
center() { # center <id>: X11 pixel center of an element
  set -- $(frame "$1")
  echo "$(( $1 + $3 / 2 )) $(( $2 + $4 / 2 + $(menubar_px) ))"
}
# inside <id>: center of an element inside the scroll area (id 24) at scroll
# offset 0: frames of scroll children are relative to the scroll content.
inside() {
  set -- $(frame 24) $(frame "$1")
  echo "$(( $1 + $5 + $7 / 2 )) $(( $2 + $6 + $8 / 2 + $(menubar_px) ))"
}
# row_of <title>: id of the (latest) row whose checkbox has that title.
row_of() {
  grep -F "kind=checkbox text=\"$1\"" "$log" | tail -n 1 | sed -E 's/.* parent=([0-9]+) .*/\1/'
}
# delete_of <row id>: id of the Delete button inside that row.
delete_of() {
  grep -E "luna: patch create id=[0-9]+ parent=$1 index=1 kind=button" "$log" | tail -n 1 | sed -E 's/.* id=([0-9]+) .*/\1/'
}
count() { grep -cF -- "$1" "$log" || true; }

i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name '^Luna TSX Todos$' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "${win:-}" ] || { echo 'window did not appear' >&2; cat "$log" >&2; exit 1; }
xdotool windowfocus "$win" || true

step 'mount'
expect 'effect ran once at mount' 'todos: total=3 open=2 done=1'
expect 'native menu bar applied' 'luna: patch set-menu window=0 menus=1'
expect 'skeleton root mounted' 'luna: patch create id=3 parent=0 index=0 kind=column'
expect 'title label mounted' 'luna: patch create id=4 parent=3 index=0 kind=label text="Todos"'
expect 'progress bar mounted' 'luna: patch create id=15 parent=3 index=2 kind=label text="[###-------]"'
expect 'draft input mounted' 'luna: patch create id=17 parent=16 index=0 kind=input'
expect 'Add starts disabled (empty draft)' 'luna: patch set-enabled id=18 enabled=false'
expect 'first keyed row got a dynamic id' 'luna: patch create id=1073741824 parent=25 index=0 kind=row'
expect 'frames placed' 'luna: frame id=18 '
absent 'no row-level duplicates' 'luna: patch create id=1073741834'
# The app declares a 460x560 primary window: the host must open it at that
# size (it used to stay at the 360x240 host default).
expect 'declared primary window size sent' 'luna: patch set-window-size window=0 size=460x560'
# The declared size is the content surface (what the app lays out in), like on
# macOS and Windows: the native menu bar is on top of it, so the X11 window is
# the menu bar taller.
i=0
while [ "$(viewport_h)" != 560 ] 2>/dev/null; do
  i=$((i+1))
  [ "$i" -lt 100 ] || { echo "FAILED: viewport is $(viewport_h) high, wanted 560" >&2; cat "$log" >&2; exit 1; }
  sleep 0.1
done
eval "$(xdotool getwindowgeometry --shell "$win")"
[ "$WIDTH" = 460 ] && [ "$HEIGHT" -gt 560 ] && [ "$HEIGHT" -lt 640 ] || { echo "FAILED: window is ${WIDTH}x${HEIGHT}, wanted 460 wide and the menu bar taller than 560" >&2; cat "$log" >&2; exit 1; }
echo "ok: content surface opened at the declared 460x560 (window ${WIDTH}x${HEIGHT} with the menu bar)"
# Make room for the whole list so every element is on screen for real clicks.
xdotool windowsize "$win" 460 700
expect 'resize event' 'luna: event resized'
# The width is already 460, so wait for the taller viewport (700 minus the
# menu bar) to be laid out before computing click positions.
i=0
while [ "$(viewport_h)" -lt 600 ] 2>/dev/null; do
  i=$((i+1))
  [ "$i" -lt 100 ] || { echo 'FAILED: viewport did not grow with the window' >&2; cat "$log" >&2; exit 1; }
  sleep 0.1
done
expect 'frames follow the viewport' 'luna: frame id=3 x=0 y=0 w=460 h='

step 'keyboard: type a todo, Add enables, click Add'
xdotool mousemove --window "$win" $(center 17) click 1
sleep 0.3
xdotool type --delay 40 'Buy milk'
expect 'typing reaches core' 'luna: event text-changed id=17 text="Buy milk"'
expect 'Add enabled by the draft' 'luna: patch set-enabled id=18 enabled=true'
xdotool mousemove --window "$win" $(center 18) click 1
expect 'Add pressed' 'luna: event pressed id=18'
expect 'effect saw the new list' 'todos: total=4 open=3 done=1'
expect 'one new keyed row appended' 'luna: patch create id=1073741834 parent=25 index=3 kind=row'
expect 'row checkbox carries the title' 'kind=checkbox text="Buy milk"'
expect 'total stat updated in place' 'luna: patch set-text id=7 text="4"'
expect 'open stat updated in place' 'luna: patch set-text id=10 text="3"'
expect 'Add disabled again' 'luna: patch set-enabled id=18 enabled=false'

step 'visual styles: patches and real pixels'
expect 'root surface colour patched at mount' 'luna: patch set-visual id=3 color=- bg=#f3f4f6'
expect 'title typography patched' 'luna: patch set-visual id=4 color=#111827 bg=- font=24/700/-'
expect 'stat card is a bordered rounded card' 'luna: patch set-visual id=6 color=- bg=#ffffff font=-/-/- align=- border=#d1d5db/1 radius=8'
expect 'progress bar is muted monospace' 'luna: patch set-visual id=15 color=#6b7280 bg=- font=-/-/monospace'
expect 'primary Add button' 'luna: patch set-visual id=18 color=#ffffff bg=#2563eb'
expect 'completed row is muted' 'color=#6b7280 bg=- font=-/-/- align=- border=-/0 radius=0 opacity=1'
expect 'danger button' 'color=#ffffff bg=#dc2626'
if command -v xwd >/dev/null 2>&1; then
  # What GTK painted, read back from the X server (light theme): the surface
  # behind the layout, a white stat card, the blue Add button (radius 6: sample
  # inside the corner arc) and the red Delete button of the first row.
  shot() { python3 "$(dirname "$0")/xwd_pixels.py" "$win" "$@"; }
  pix() { # pix <id> <dx> <dy>: "x,y" in window coordinates of a point inside the frame
    set -- "$2" "$3" $(frame "$1")
    echo "$(( $3 + $1 )),$(( $4 + $2 + $(menubar_px) ))"
  }
  pixel_is() { # pixel_is <description> <point> <rrggbb>
    got=$(shot "$2" | awk '{print $2}')
    [ "$got" = "$3" ] || { echo "FAILED: $1: pixel $2 is $got, wanted $3" >&2; exit 1; }
    echo "ok: $1 ($3)"
  }
  pixel_is 'surface painted behind the layout' "$(pix 3 3 3)" f3f4f6
  pixel_is 'stat card is white' "$(pix 6 12 20)" ffffff
  pixel_is 'stat card border is drawn' "$(pix 6 60 0)" d1d5db
  pixel_is 'Add button is the accent colour' "$(pix 18 10 12)" 2563eb
  # the card corner is rounded: the extreme corner pixel shows the surface
  pixel_is 'card corner is rounded (radius 8)' "$(pix 6 0 0)" f3f4f6
elif [ -n "${LUNA_REQUIRE_PIXELS:-}" ]; then
  echo 'FAILED: xwd is not installed (apt install x11-apps) but LUNA_REQUIRE_PIXELS is set' >&2; exit 1
else
  echo 'skip: xwd not installed (apt install x11-apps), pixel checks skipped'
fi

step 'toggle a row and filter'
xdotool mousemove --window "$win" $(inside 1073741828) click 1
expect 'row toggled' 'luna: event toggled id=1073741828 checked=true'
expect 'effect saw it' 'todos: total=4 open=2 done=2'
expect 'done stat updated' 'luna: patch set-text id=13 text="2"'
xdotool mousemove --window "$win" $(center 21) click 1
expect 'Open filter pressed' 'luna: event pressed id=21'
expect 'Open button becomes the active filter' 'luna: patch set-enabled id=21 enabled=false'
expect 'All button re-enabled' 'luna: patch set-enabled id=20 enabled=true'
expect 'All button loses its active marker' 'luna: patch set-text id=20 text="All"'
xdotool mousemove --window "$win" $(center 20) click 1
expect 'All filter pressed' 'luna: event pressed id=20'

step 'delete a row, clear completed from the native menu'
row=$(row_of 'Buy milk')
del=$(delete_of "$row")
[ -n "$row" ] && [ -n "$del" ] || { echo 'FAILED: could not find the Buy milk row' >&2; cat "$log" >&2; exit 1; }
xdotool mousemove --window "$win" $(inside "$del") click 1
expect 'Delete pressed' "luna: event pressed id=$del"
expect 'effect saw the removal' 'todos: total=3 open=1 done=2'
expect 'removed row destroyed' "luna: patch remove id=$row"
mo=$(menubar_px)
xdotool windowfocus --sync "$win" || true
xdotool mousemove --window "$win" 24 $(( mo > 4 ? mo / 2 : 10 )) click 1
sleep 0.2
xdotool key Down
sleep 0.08
xdotool key Return
expect 'menu item activated' 'luna: event menu-selected id=1'
expect 'completed todos cleared' 'todos: total=1 open=1 done=0'

step 'keyboard: Escape clears the draft'
xdotool mousemove --window "$win" $(center 17) click 1
sleep 0.2
xdotool type --delay 40 'x'
expect 'draft typed' 'luna: event text-changed id=17 text="x"'
xdotool key Escape
expect 'Escape reaches core' 'luna: event key-pressed key="Escape" mods=0'
expect 'draft cleared' 'luna: patch set-text id=17 text=""'

step 'the skeleton was built once'
for id in 3 4 15 17 18 24; do
  [ "$(count "luna: patch create id=$id ")" -eq 1 ] || { echo "FAILED: static element id=$id was created more than once" >&2; cat "$log" >&2; exit 1; }
done
echo 'ok: every static element was created exactly once'

step 'clean close'
python3 "$(dirname "$0")/x11-close.py" "$win"
wait "$pid" || true
trap - EXIT HUP INT TERM
expect 'close requested' 'luna: event close-requested window=0'
expect 'host closed' 'luna: close'
rm -f "$log"

# The same app under a dark GTK theme: the palette tokens switch with the
# system theme, so the very first style patches already carry the dark colours.
step 'dark theme palette'
log="$(mktemp)"
GTK_THEME=Adwaita:dark GTK_IM_MODULE=gtk-im-context-simple NO_AT_BRIDGE=1 "$exe" --trace > "$log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true; rm -f "$log"' EXIT HUP INT TERM
i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name '^Luna TSX Todos$' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "${win:-}" ] || { echo 'dark window did not appear' >&2; cat "$log" >&2; exit 1; }
expect 'dark surface' 'luna: patch set-visual id=3 color=- bg=#111827'
expect 'dark title text' 'luna: patch set-visual id=4 color=#f3f4f6'
expect 'dark card' 'luna: patch set-visual id=6 color=- bg=#1f2937 font=-/-/- align=- border=#4b5563/1'
expect 'dark accent button' 'luna: patch set-visual id=18 color=#111827 bg=#60a5fa'
expect 'frames placed (dark)' 'luna: frame id=18 '
if command -v xwd >/dev/null 2>&1; then
  sleep 0.5
  off=$(menubar_px)
  got=$(python3 "$(dirname "$0")/xwd_pixels.py" "$win" "3,$(( off + 3 ))" | awk '{print $2}')
  [ "$got" = "111827" ] || { echo "FAILED: dark surface pixel is $got, wanted 111827" >&2; exit 1; }
  echo 'ok: dark surface painted (111827)'
fi
kill "$pid" 2>/dev/null || true
wait "$pid" 2>/dev/null || true
trap - EXIT HUP INT TERM
rm -f "$log"
echo 'GTK TSX app end-to-end passed'
