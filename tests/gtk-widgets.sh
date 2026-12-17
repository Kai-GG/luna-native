#!/bin/sh
# End-to-end check of the widgets gallery (examples/widgets, compiled from
# app.luna.tsx by luna-tsx) on GTK 3 with real X11 input from xdotool: images
# decoded by GdkPixbuf (PNG, JPEG, raw RGBA, a corrupt file) and painted at the
# right pixels, Select, Slider, Progress, the right-click context menu, the
# keyboard shortcuts and the keyed <For> reorder that must move the native
# widgets instead of recreating them. Run under xvfb-run or an existing X11
# display:
#   moon build cmd/widgets --target native
#   xvfb-run -a sh tests/gtk-widgets.sh
# With GDK_SCALE=2 the window is HiDPI: logical frames are doubled into X11
# pixels for xdotool and for the pixel checks.
set -eu
S="${GDK_SCALE:-1}"
exe="${1:-_build/native/debug/build/cmd/widgets/widgets.exe}"
here="$(dirname "$0")"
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
count() { grep -cF -- "$1" "$log" || true; }
frame() { # frame <id>: "x y w h" (logical pixels) of the last frame line for that id
  grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'
}
viewport_h() { grep -F "luna: viewport " "$log" | tail -n 1 | sed -E 's/.* viewport [0-9]+x([0-9]+).*/\1/'; }
menubar_px() { # height of the GtkMenuBar above the layout surface, X11 pixels
  wh=$(xwininfo -id "$win" | awk '/Height:/ {print $2}')
  off=$(( wh - $(viewport_h) * S ))
  [ "$off" -ge 0 ] && echo "$off" || echo 0
}
center() { # center <id>: X11 pixel coordinates of the center of an element
  set -- $(frame "$1")
  echo "$(( ($1 + $3 / 2) * S )) $(( ($2 + $4 / 2) * S + $(menubar_px) ))"
}
at() { # at <id> <dx> <dy>: X11 pixel coordinates of a logical offset inside an element
  set -- "$2" "$3" $(frame "$1")
  echo "$(( ($3 + $1) * S )) $(( ($4 + $2) * S + $(menubar_px) ))"
}
pix() { # pix <id> <dx> <dy>: window pixel (x,y) of a logical offset inside an element
  set -- "$2" "$3" $(frame "$1")
  echo "$(( ($3 + $1) * S )),$(( ($4 + $2) * S + $(menubar_px) ))"
}

i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name '^Luna Widgets$' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "${win:-}" ] || { echo 'window did not appear' >&2; cat "$log" >&2; exit 1; }
xdotool windowfocus "$win" || true

step 'mount: widgets are created and their state follows'
expect 'image mounted' 'luna: patch create id=7 parent=6 index=0 kind=image'
expect 'png sent' 'luna: patch set-image id=7 source=encoded format=png bytes=79'
expect 'jpeg sent' 'luna: patch set-image id=8 source=encoded format=jpeg bytes=214'
expect 'jpeg cover fit sent' 'luna: patch set-image-fit id=8 fit=cover'
expect 'rgba sent' 'luna: patch set-image id=9 source=rgba size=2x2 bytes=16'
expect 'rgba fill fit sent' 'luna: patch set-image-fit id=9 fit=fill'
expect 'select mounted' 'luna: patch create id=16 parent=14 index=1 kind=select'
expect 'options sent' 'luna: patch set-options id=16 options="Light","Dark","System"'
expect 'selection sent' 'luna: patch set-selected id=16 index=0'
expect 'slider range sent' 'luna: patch set-range id=19 min=0 max=100 step=5'
expect 'slider value sent' 'luna: patch set-value id=19 value=40'
expect 'progress fraction sent' 'luna: patch set-progress id=21 value=0.4 indeterminate=false'
expect 'context menu sent' 'luna: patch set-context-menu id=24 items=4'
expect 'frames placed' 'luna: frame id=19 '
expect 'png decoded by GdkPixbuf' 'luna: event image-decoded id=7 size=16x8'
expect 'jpeg decoded by GdkPixbuf' 'luna: event image-decoded id=8 size=32x16'
expect 'rgba accepted' 'luna: event image-decoded id=9 size=2x2'
expect 'corrupt image refused without a crash' 'luna: event image-decoded id=10 size=0x0'
expect 'natural size of the image without a style' 'luna: frame id=11 '
set -- $(frame 11)
[ "$3" = 16 ] && [ "$4" = 8 ] || { echo "FAILED: the unsized image is $3x$4, wanted its natural 16x8" >&2; exit 1; }
echo 'ok: the unsized image takes its natural size (16x8)'
expect 'the app saw the decodes and the failure' 'luna: patch set-text id=12 text="png 16x8, jpeg 32x16, corrupt rejected"'

step 'pixels: what GTK really painted'
if command -v xwd >/dev/null 2>&1; then
  sleep 0.6
  check() { # check <description> <point=rrggbb[:tol]>...
    d="$1"; shift
    python3 "$here/xwd_check.py" "$win" "$@" >/dev/null || { echo "FAILED: $d" >&2; python3 "$here/xwd_check.py" "$win" "$@" >&2 || true; exit 1; }
    echo "ok: $d"
  }
  # PNG, contain in a 96x48 frame of the same 2:1 shape: red | blue
  check 'png: left half red, right half blue' "$(pix 7 12 24)=ff0000:3" "$(pix 7 84 24)=0000ff:3"
  # JPEG 32x16 in a 64x64 frame, cover: scaled to 128x64 and cropped: green | orange
  check 'jpeg: left half green, right half orange (cover)' "$(pix 8 10 32)=00a000:14" "$(pix 8 54 32)=ffc800:14"
  # raw RGBA 2x2 stretched to 48x48: red, green, blue at the corners
  check 'rgba: corners are the pixels' "$(pix 9 2 2)=ff0000:30" "$(pix 9 45 2)=00ff00:30" "$(pix 9 2 45)=0000ff:30"
  # the corrupt image draws nothing: the surface colour shows
  check 'corrupt image: nothing is painted' "$(pix 10 16 16)=f3f4f6:2"
else
  if [ -n "${LUNA_REQUIRE_PIXELS:-}" ]; then
    echo 'FAILED: xwd is not installed but LUNA_REQUIRE_PIXELS is set' >&2; exit 1
  fi
  echo 'skip: xwd not installed, pixel checks skipped'
fi

step 'image fit changes only the fit'
n_images=$(count 'luna: patch set-image id=8 ')
xdotool mousemove --window "$win" $(center 13) click 1
expect 'fit button pressed' 'luna: event pressed id=13'
expect 'fit patch only' 'luna: patch set-image-fit id=8 fit=contain'
[ "$(count 'luna: patch set-image id=8 ')" -eq "$n_images" ] || { echo 'FAILED: the pixels were sent again for a fit change' >&2; exit 1; }
echo 'ok: the pixels were not sent again'
if command -v xwd >/dev/null 2>&1; then
  sleep 0.4
  # contain: 64x32 centred in the 64x64 frame, letterboxed bands top and bottom
  check 'jpeg contain: letterbox band' "$(pix 8 32 5)=f3f4f6:3" "$(pix 8 10 32)=00a000:14"
fi

step 'select: a native drop-down reports the user choice'
xdotool mousemove --window "$win" $(center 16) click 1
sleep 0.4
xdotool key Down
sleep 0.1
xdotool key Return
expect 'option chosen' 'luna: event option-selected id=16 index='
expect 'the app mirrored the choice' 'luna: patch set-text id=17 text="Theme: '
absent 'no selection echo back to the control' 'luna: patch set-selected id=16 index=1'

step 'slider: a drag reports a snapped value, progress follows'
xdotool mousemove --window "$win" $(center 19) click 1
expect 'slider moved by the click' 'luna: event value-changed id=19 value='
v=$(grep -F 'luna: event value-changed id=19 value=' "$log" | tail -n 1 | sed -E 's/.*value=([0-9.]+).*/\1/')
case "$v" in *.*) echo "FAILED: slider value $v is not a multiple of the step 5" >&2; exit 1 ;; esac
[ $(( v % 5 )) -eq 0 ] || { echo "FAILED: slider value $v is not a multiple of the step 5" >&2; exit 1; }
echo "ok: the value $v is a multiple of the step"
expect 'volume text followed' "luna: patch set-text id=20 text=\"Volume: $v\""
expect 'progress bar followed' 'luna: patch set-progress id=21 value='
xdotool key Right
expect 'arrow key moves one step' "luna: event value-changed id=19 value=$(( v + 5 ))"
expect 'volume text followed the key' "luna: patch set-text id=20 text=\"Volume: $(( v + 5 ))\""
[ "$(count 'luna: patch set-value id=19 ')" -eq 1 ] || { echo 'FAILED: the slider was told its own value back' >&2; cat "$log" >&2; exit 1; }
echo 'ok: no set-value was echoed to the slider'
xdotool key Home
expect 'Home goes to the minimum' 'luna: event value-changed id=19 value=0'

step 'progress: indeterminate is a patch, not a rebuild'
xdotool mousemove --window "$win" $(center 22) click 1
expect 'busy toggled' 'luna: event toggled id=22 checked=true'
expect 'bar turns indeterminate' 'luna: patch set-progress id=23 value=0 indeterminate=true'

step 'context menu: right click shows a native menu'
before=$(count 'luna: event menu-selected')
xdotool mousemove --window "$win" $(center 24) click 3
sleep 0.5
xdotool key Down
sleep 0.15
xdotool key Return
expect 'Copy chosen' 'luna: event menu-selected id=25'
expect 'the app handled it' 'luna: patch set-text id=29 text="menu: copy"'
# a right click elsewhere opens no menu
xdotool mousemove --window "$win" $(center 5) click 3
sleep 0.4
xdotool key Escape
sleep 0.2
[ "$(count 'luna: event menu-selected')" -eq $(( before + 1 )) ] || { echo 'FAILED: an unexpected menu event' >&2; exit 1; }
echo 'ok: a right click away from the menu target selects nothing'
# the menu opens again and can be left
xdotool mousemove --window "$win" $(center 24) click 3
sleep 0.5
xdotool key Down Down
sleep 0.2
xdotool key Return
expect 'Paste chosen (the separator is skipped)' 'luna: event menu-selected id=26'
expect 'the app handled Paste' 'luna: patch set-text id=29 text="menu: paste"'

step 'keyboard shortcuts'
# (`ShortcutActivated` is synthesized by the runner after the host's key
# event, so it is not a host event in the trace: the app's reaction is.)
xdotool windowfocus "$win" || true
xdotool mousemove --window "$win" $(center 5) click 1
sleep 0.2
xdotool key ctrl+s
expect 'the key reaches core' 'luna: event key-pressed key="s" mods=18'
expect 'Mod+S: the app counted a save' 'luna: patch set-text id=30 text="Saved 1 times'
xdotool key ctrl+shift+z
expect 'Mod+Shift+Z: the app reset the counter' 'luna: patch set-text id=30 text="Saved 0 times'
xdotool key ctrl+alt+s
expect 'Ctrl+Alt+S still reaches the key handler' 'luna: event key-pressed key="s" mods=22'
xdotool key ctrl+s
expect 'Mod+S again' 'luna: patch set-text id=30 text="Saved 1 times' 2
sleep 0.3
[ "$(count 'luna: patch set-text id=30 ')" -eq 3 ] || { echo 'FAILED: only the declared chords may change the counter' >&2; cat "$log" >&2; exit 1; }
echo 'ok: exactly the declared chords activated their shortcuts'

step 'keyed <For> reorder moves native widgets'
rows=36
row1=$(grep -E "luna: patch create id=[0-9]+ parent=$rows index=0 kind=row" "$log" | head -n 1 | sed -E 's/.* id=([0-9]+) .*/\1/')
in1=$(grep -E "luna: patch create id=[0-9]+ parent=$row1 index=0 kind=input" "$log" | head -n 1 | sed -E 's/.* id=([0-9]+) .*/\1/')
[ -n "$row1" ] && [ -n "$in1" ] || { echo 'FAILED: could not find the first list row' >&2; cat "$log" >&2; exit 1; }
xdotool mousemove --window "$win" $(center "$in1") click 1
sleep 0.3
xdotool type --delay 40 'abc'
expect 'text typed into the first row' "luna: event text-changed id=$in1 text=\"abc\""
creates=$(count 'kind=input')
removes=$(count 'luna: patch remove')
xdotool mousemove --window "$win" $(center 32) click 1
expect 'Reverse pressed' 'luna: event pressed id=32'
expect 'rows moved in place' 'luna: patch move id='
expect 'the order text followed' 'luna: patch set-text id=34 text="Order: gamma,beta,alpha"'
[ "$(count 'kind=input')" -eq "$creates" ] || { echo 'FAILED: a row input was created again by the reorder' >&2; cat "$log" >&2; exit 1; }
[ "$(count 'luna: patch remove')" -eq "$removes" ] || { echo 'FAILED: a row was removed by the reorder' >&2; cat "$log" >&2; exit 1; }
echo 'ok: the reorder created and removed nothing'
sleep 0.4
# the typed text lives in the native entry: it is still there after the move
xdotool mousemove --window "$win" $(center "$in1") click 1
sleep 0.3
xdotool key End
xdotool type --delay 40 'd'
expect 'the moved entry kept its text (native widget identity)' "luna: event text-changed id=$in1 text=\"abcd\""
xdotool mousemove --window "$win" $(center 33) click 1
expect 'Rotate pressed' 'luna: event pressed id=33'
expect 'rotated order' 'luna: patch set-text id=34 text="Order: beta,alpha,gamma"'
[ "$(count 'kind=input')" -eq "$creates" ] || { echo 'FAILED: a row input was created again by the rotation' >&2; exit 1; }

step 'every static widget was created exactly once'
for id in 7 8 9 10 11 16 19 21 23 24; do
  [ "$(count "luna: patch create id=$id ")" -eq 1 ] || { echo "FAILED: element id=$id was created more than once" >&2; cat "$log" >&2; exit 1; }
done
echo 'ok: the skeleton was built once'

step 'clean close'
python3 "$here/x11-close.py" "$win"
wait "$pid" || true
trap - EXIT HUP INT TERM
expect 'close requested' 'luna: event close-requested window=0'
expect 'host closed' 'luna: close'
rm -f "$log"
echo 'GTK widgets gallery end-to-end passed'
