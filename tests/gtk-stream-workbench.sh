#!/bin/sh
# End-to-end check of the Luna Stream & Log Workbench (examples/stream_workbench,
# compiled from app.luna.tsx + components.luna.tsx by luna-tsx) on GTK 3 with
# real X11 input from xdotool, against the app's own loopback fixture server
# (`--fixture`: no internet) and a temporary LUNA_DATA_DIR:
#   boot -> Connect streams SSE events into the VirtualList (progress, counters,
#   status) -> a row click fills the Inspector -> 10,000 benchmark rows keep a
#   constant number of native widgets while scrolling -> Tabs switch -> notes are
#   typed and Ctrl+S writes the data file -> the tray checkbox sends SetTray /
#   RemoveTray and the test button sends Notify (LUNA_DISABLE_NOTIFY: nothing is
#   spawned) -> Stop cancels a never-ending stream -> clean close -> a second
#   run restores the session.
# Run under xvfb-run or an existing X11 display:
#   moon build cmd/stream_workbench --target native
#   xvfb-run -a sh tests/gtk-stream-workbench.sh
set -eu
exe="${1:-_build/native/debug/build/cmd/stream_workbench/stream_workbench.exe}"
here="$(dirname "$0")"
data="$(mktemp -d)"
log="$(mktemp)"
pid=""
cleanup() { [ -n "$pid" ] && kill "$pid" 2>/dev/null || true; rm -rf "$log" "$data"; }
trap cleanup EXIT HUP INT TERM

# ids of the statically mounted widgets (see app.luna.tsx / app.gen.mbt);
# the widgets of a tab and the rows of the list are runtime-ID nodes (>= 2^30)
URL=18; TOKEN=19; CONNECT=20; STOP=21; PROGRESS=23; PROGRESS_TEXT=24
FILTER=45; BENCH_SMALL=46; BENCH=47; CLEAR=48; LIST_COUNT=49; LIST=51
TAB_INSPECTOR=57; TAB_NOTES=59; TAB_SETTINGS=61; STATUS=63

step() { echo "== $*"; }
from=0
mark() { from=$(wc -l < "$log"); }
newlog() { tail -n +"$((from + 1))" "$log"; }
fail() { echo "FAILED: $1" >&2; [ -n "${LUNA_KEEP_LOG:-}" ] && cp "$log" "$LUNA_KEEP_LOG"; tail -n 120 "$log" >&2; exit 1; }
expect() { # expect <description> <fixed string> [count]   (since the last mark)
  want="${3:-1}"
  i=0
  while [ "$i" -lt 100 ]; do
    got=$(newlog | grep -cF -- "$2" || true)
    [ "$got" -ge "$want" ] && { echo "ok: $1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  fail "$1 (wanted $want x '$2')"
}
absent() { # absent <description> <fixed string>  (since the last mark)
  if newlog | grep -qF -- "$2"; then fail "$1"; fi
  echo "ok: $1"
}
count() { newlog | grep -cF -- "$1" || true; }
frame() { grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'; }
viewport_h() { grep -F "luna: viewport " "$log" | tail -n 1 | sed -E 's/.* viewport [0-9]+x([0-9]+).*/\1/'; }
menubar_px() {
  wh=$(xwininfo -id "$win" | awk '/Height:/ {print $2}')
  off=$(( wh - $(viewport_h) ))
  [ "$off" -ge 0 ] && echo "$off" || echo 0
}
center() { set -- $(frame "$1"); echo "$(( $1 + $3 / 2 )) $(( $2 + $4 / 2 + $(menubar_px) ))"; }
# a child of a scroll reports its frame relative to the scroll: click it at the scroll's origin plus its own frame
click_in_scroll() { # click_in_scroll <scroll id> <child id>
  set -- $(frame "$1") $(frame "$2")
  xdotool mousemove --window "$win" "$(( $1 + $5 + $7 / 2 ))" "$(( $2 + $6 + $8 / 2 + $(menubar_px) ))" click 1
}
click() { xdotool mousemove --window "$win" $(center "$1") click "${2:-1}"; }
settle() { sleep "${1:-0.3}"; }
# the id of the widget created last with this kind and text (tabs and list rows are mounted on demand)
created() { # created <kind> <text>
  grep -F "kind=$1 text=\"$2\"" "$log" | tail -n 1 | sed -E 's/.*patch create id=([0-9]+) .*/\1/'
}
# mounted rows of the list: rows created under the list's content column minus the ones removed again
live_rows() {
  awk '/luna: patch create id=[0-9]+ parent=52 index=[0-9]+ kind=row/ { sub("id=","",$4); rows[$4]=1; n++ }
       /luna: patch remove id=[0-9]+/ { sub("id=","",$4); if ($4 in rows) { delete rows[$4]; n-- } }
       END { print n+0 }' "$log"
}
live() { live_rows; }

start_app() {
  : > "$log"
  from=0
  LUNA_DISABLE_NOTIFY=1 LUNA_DATA_DIR="$data" GTK_IM_MODULE=gtk-im-context-simple NO_AT_BRIDGE=1 \
    "$exe" --fixture --trace > "$log" 2>&1 &
  pid=$!
  i=0
  while [ "$i" -lt 100 ]; do
    win=$(xdotool search --name '^Stream Workbench' 2>/dev/null | head -n 1 || true)
    [ -n "$win" ] && break
    i=$((i+1)); sleep 0.1
  done
  [ -n "${win:-}" ] || fail 'window did not appear'
  xdotool windowfocus "$win" || true
}
close_app() {
  python3 "$here/x11-close.py" "$win"
  wait "$pid" || fail "the app exited with an error"
  pid=""
  expect 'close requested' 'luna: event close-requested window=0'
  expect 'host closed' 'luna: close'
}

step 'boot: window, fixture server, data directory, no tray yet'
mark
start_app
expect 'the fixture server announced itself' 'luna-fixture: http://127.0.0.1:'
expect 'the data file location is under LUNA_DATA_DIR' "luna-data: $data/stream_workbench.json"
expect 'window title' 'luna: patch set-title window=0 title="Stream Workbench - Idle"'
expect 'the endpoint box is pre-filled with the fixture' "luna: patch set-text id=$URL text=\"fixture\""
expect 'the token box is a password box' "luna: patch set-password id=$TOKEN password=true"
expect 'the filter box has a placeholder' "luna: patch set-placeholder id=$FILTER text=\"Filter rows (Enter)...\""
expect 'no saved data yet' 'text="No saved session yet"'
expect 'the empty list explains itself' 'Connect to a stream, load benchmark rows, or drop a .log file here.'
expect 'no tray without the preference (protocol v9 RemoveTray)' 'luna: patch remove-tray'
absent 'no row exists yet' 'text="#1"'

step 'SSE: Connect streams events into the VirtualList with progress and counters'
mark
click $CONNECT
expect 'connecting' 'title="Stream Workbench - Connecting'
expect 'the progress bar sweeps while the size is unknown' "luna: patch set-progress id=$PROGRESS value=0 indeterminate=true"
expect 'Stop is enabled' "luna: patch set-enabled id=$STOP enabled=true"
expect 'streaming' 'title="Stream Workbench - Streaming'
expect 'the first event is a row' 'kind=label text="#1"'
expect 'the last event arrived' "luna: patch set-text id=$LIST_COUNT text=\"8 of 8 rows\""
expect 'the stream finished' 'title="Stream Workbench - Done'
expect 'Connect is enabled again' "luna: patch set-enabled id=$CONNECT enabled=true"
expect 'the event counter followed' "luna: patch set-text id=$PROGRESS_TEXT text=\"8 events"
absent 'no error banner' 'The server answered'

step 'selection: a row click fills the Inspector'
mark
row=$(grep -F "kind=label text=\"#3\"" "$log" | tail -n 1 | sed -E 's/.*parent=([0-9]+) .*/\1/')
[ -n "$row" ] || fail 'row #3 was not created'
click_in_scroll $LIST "$row"
expect 'the row click reaches the app' "luna: event clicked id=$row"
expect 'the inspector shows the row' 'text="#3 tick (sse)"'
expect 'the link button is enabled' 'enabled=true'

step 'filter: Enter applies it'
mark
click $FILTER; settle 0.2
xdotool type --delay 40 'done'
settle 0.2
absent 'typing alone does not filter' "text=\"1 of 8 rows\""
xdotool key Return
expect 'Enter applies the filter' "luna: patch set-text id=$LIST_COUNT text=\"1 of 8 rows\""
mark
xdotool key ctrl+a BackSpace Return
expect 'an empty filter shows everything' "luna: patch set-text id=$LIST_COUNT text=\"8 of 8 rows\""

step '10,000 rows: a constant number of native widgets however far the list is scrolled'
mark
click $BENCH
expect 'ten thousand rows' "luna: patch set-text id=$LIST_COUNT text=\"10000 of 10000 rows\""
settle 0.5
base_live=$(live)
echo "mounted rows after the load: $base_live"
[ "$base_live" -gt 3 ] && [ "$base_live" -lt 60 ] || fail "$base_live mounted rows for a 10,000-row virtual list"
mark
set -- $(center $LIST)
xdotool mousemove --window "$win" "$1" "$2"
n=0
while [ "$n" -lt 40 ]; do xdotool click 5; n=$((n+1)); done
settle 0.6
expect 'the host reports the scroll' "luna: event scrolled id=$LIST "
after_live=$(live)
echo "mounted rows after scrolling: $after_live"
[ "$after_live" -lt 60 ] || fail "scrolling grew the mounted rows to $after_live"
[ "$after_live" -le $((base_live + 8)) ] || fail "the mounted rows drifted from $base_live to $after_live"

step 'Tabs: Notes & Files, then Settings & System, then back'
mark
click $TAB_NOTES
expect 'the notes tab mounted' 'text="SESSION NOTES (saved in the data file)"'
expect 'the notes box exists' 'kind=textarea'
mark
click $TAB_SETTINGS
expect 'the settings tab mounted' 'text="Show the system tray icon"'
expect 'the data location is shown' "text=\"$data/stream_workbench.json\""
mark
click $TAB_INSPECTOR
absent 'switching back keeps the list (no list rebuild)' 'patch remove id=51'

step 'notes: typing marks the session dirty, Ctrl+S writes the data file'
click $TAB_NOTES; settle 0.4
notes=$(created textarea '')
[ -n "$notes" ] || fail 'the notes box was not created'
mark
click "$notes"; settle 0.3
xdotool type --delay 40 'ship it'
expect 'notes typed' "luna: event text-changed id=$notes text=\"ship it\""
expect 'the window is dirty' 'title="Stream Workbench - Done *"'
click $STATUS; settle 0.2
xdotool key ctrl+s
expect 'saving' "luna: patch set-text id=$STATUS text=\"Saved to $data/stream_workbench.json\""
expect 'the window is clean again' 'title="Stream Workbench - Done"'
[ -f "$data/stream_workbench.json" ] || fail 'the data file was not written'
grep -q 'ship it' "$data/stream_workbench.json" || fail 'the note is not in the data file'
grep -q 'token' "$data/stream_workbench.json" && fail 'the token must never be saved'
[ ! -e "$data/stream_workbench.json.tmp" ] || fail 'the temporary file was left behind'
echo 'ok: the data file holds the note'

step 'tray and notification (protocol v9): the host receives SetTray, Notify and RemoveTray'
click $TAB_SETTINGS; settle 0.4
tray_box=$(created checkbox 'Show the system tray icon')
notify_btn=$(created button 'Send test notification')
[ -n "$tray_box" ] && [ -n "$notify_btn" ] || fail 'the settings widgets were not created'
mark
click "$tray_box"
expect 'the tray was shown' 'luna: patch set-tray title="Luna" tooltip="Luna Stream Workbench" icon=true items=5'
expect 'the tray text follows' 'text="Tray icon on (clicked 0 times)"'
mark
click "$notify_btn"
expect 'a notification was requested' 'luna: patch notify title="Luna Stream Workbench" body="Test notification: '
mark
click "$tray_box"
expect 'the tray was removed' 'luna: patch remove-tray'
expect 'the tray text follows' 'text="Tray icon off"'
mark
click "$tray_box"
expect 'the tray is back (kept for the next run)' 'luna: patch set-tray title="Luna"'

step 'Stop: a never-ending stream is cancelled'
mark
click $URL; settle 0.2
xdotool key ctrl+a; xdotool type --delay 30 'fixture:forever'
expect 'the endpoint typed' "luna: event text-changed id=$URL text=\"fixture:forever\""
click $CONNECT
expect 'streaming the endless feed' 'title="Stream Workbench - Streaming'
expect 'the tray menu follows the state (Stop enabled)' 'luna: patch set-tray title="Luna" tooltip="Luna Stream Workbench - streaming"'
settle 0.5
click $STOP
expect 'stopped' 'title="Stream Workbench - Stopped'
expect 'the status line says so' "luna: patch set-text id=$STATUS text=\"Stopped the stream\""
expect 'Connect is enabled again' "luna: patch set-enabled id=$CONNECT enabled=true"
absent 'no error banner for a cancel' 'Network error'

step 'errors: an unusable endpoint shows a banner that can be dismissed'
mark
click $URL; settle 0.2
xdotool key ctrl+a; xdotool type --delay 30 'ftp://example.com/feed'
click $CONNECT
expect 'banner' 'text="Only http and https URLs are supported."'
dismiss=$(created button 'Dismiss')
[ -n "$dismiss" ] || fail 'no Dismiss button'
mark
click "$dismiss"
expect 'banner removed' 'luna: patch remove id='

step 'save, then close cleanly'
mark
click $URL; settle 0.2
xdotool key ctrl+a; xdotool type --delay 30 'fixture'
click $STATUS; settle 0.2
xdotool key ctrl+s
expect 'saved' "luna: patch set-text id=$STATUS text=\"Saved to $data/stream_workbench.json\""
grep -q '"tray": true' "$data/stream_workbench.json" || fail 'the tray preference is not saved'
close_app

step 'restart: the data file restores the endpoint, notes and tray preference'
mark
start_app
expect 'the file was read' 'text="Loaded the saved session"'
expect 'the endpoint restored' "luna: patch set-text id=$URL text=\"fixture\""
expect 'the tray restored from the saved preference' 'luna: patch set-tray title="Luna"'
absent 'a fresh load is not dirty' 'Stream Workbench - Idle *'
click $TAB_NOTES; settle 0.4
expect 'the note restored' 'ship it'

step 'clean close'
mark
close_app
echo 'GTK stream workbench end-to-end passed'
