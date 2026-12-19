#!/bin/sh
# End-to-end check of the Luna Stream & Log Workbench (examples/stream_workbench,
# compiled from app.luna.tsx + components.luna.tsx by luna-tsx) on AppKit through
# Accessibility automation (System Events) and CGEvent clicks. It runs against the
# app's own loopback fixture server (`--fixture`, no internet) and a temporary
# LUNA_DATA_DIR: boot -> Connect streams SSE events into the VirtualList (NSURLSession,
# progress, counters) -> a row click fills the Inspector -> 10,000 benchmark rows keep
# a constant number of mounted rows -> Tabs switch -> notes are typed and Cmd+S writes
# the data file -> the tray checkbox sends SetTray / RemoveTray (an NSStatusItem) and the
# test button sends Notify from an UNBUNDLED binary (no bundle identifier: it must be
# recorded and must never raise) -> Stop cancels a never-ending stream -> clean close ->
# a second run restores the session.
# Needs Accessibility permission and an interactive user session.
#   moon build cmd/stream_workbench_macos --target native
#   sh tests/macos-stream-workbench.sh "$(pwd)/_build/native/debug/build/cmd/stream_workbench_macos/stream_workbench_macos.exe"
set -eu
exe=${1:?Pass the absolute path to stream_workbench_macos.exe}
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/luna-stream-workbench.XXXXXX")
data="$tmp/data"
mkdir -p "$data"
log="$tmp/trace.log"
pid=
cleanup() {
  [ -z "$pid" ] || kill "$pid" 2>/dev/null || true
  if [ -n "${LUNA_KEEP_LOG:-}" ]; then cp "$log" "$LUNA_KEEP_LOG" 2>/dev/null || true; fi
  rm -rf "$tmp"
}
trap cleanup EXIT HUP INT TERM

# ids of the statically mounted widgets (see app.luna.tsx / app.gen.mbt)
URL=18; CONNECT=20; STOP=21; PROGRESS=23; PROGRESS_TEXT=24
FILTER=45; BENCH=47; LIST_COUNT=49; LIST=51
TAB_NOTES=59; TAB_SETTINGS=61; STATUS=63

from=0
mark() { from=$(wc -l < "$log" 2>/dev/null || echo 0); }
newlog() { tail -n +"$((from + 1))" "$log"; }
fail() { echo "FAILED: $1" >&2; tail -n 150 "$log" >&2; exit 1; }
expect() { # expect <fixed string> [minimum number of matching lines]   (since the last mark)
  want=${2:-1}
  i=0
  while [ "$i" -lt 150 ]; do
    if [ "$(newlog | grep -cF -- "$1" || true)" -ge "$want" ]; then echo "ok: $1"; return 0; fi
    i=$((i+1)); sleep 0.1
  done
  fail "trace line missing: $1"
}
absent() { # absent <description> <fixed string>   (since the last mark)
  if newlog | grep -qF -- "$2"; then fail "$1"; fi
  echo "ok: $1"
}
frame() { grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'; }
# the mounted rows of the list: rows created under the list's content column minus the ones removed again
live_rows() {
  awk '/luna: patch create id=[0-9]+ parent=52 index=[0-9]+ kind=row/ { sub("id=","",$4); rows[$4]=1; n++ }
       /luna: patch remove id=[0-9]+/ { sub("id=","",$4); if ($4 in rows) { delete rows[$4]; n-- } }
       END { print n+0 }' "$log"
}
created() { # created <kind> <text>: the id of the widget created last with this kind and text
  grep -F "kind=$1 text=\"$2\"" "$log" | tail -n 1 | sed -E 's/.*patch create id=([0-9]+) .*/\1/'
}

swiftc -O "$here/macos-input.swift" -o "$tmp/input"
"$tmp/input" source com.apple.keylayout.ABC || echo "warning: could not select the ABC layout" >&2

start_app() {
  : > "$log"
  from=0
  # LUNA_DISABLE_NOTIFY is deliberately NOT set: an unbundled binary must survive a real Notify
  LUNA_DATA_DIR="$data" "$exe" --fixture --trace > "$log" 2>&1 &
  pid=$!
  i=0
  while [ "$i" -lt 200 ]; do
    if osascript -e "tell application \"System Events\" to get name of window 1 of (first process whose unix id is $pid)" 2>/dev/null | grep -q 'Stream Workbench'; then break; fi
    i=$((i+1)); sleep 0.1
  done
  [ "$i" -lt 200 ] || fail 'Window unavailable; check Accessibility permissions'
  script="tell application \"System Events\" to tell first process whose unix id is $pid"
  # The CI display is small (1024x768) and a new window can sit near the bottom edge: put it at the top of the
  # screen so every real click below lands on it.
  osascript -e "$script" -e 'set frontmost to true' -e 'set position of window 1 to {100, 40}' -e 'end tell' >/dev/null 2>&1 || true
  sleep 0.6
}
ax() { osascript -e "$script" -e 'set frontmost to true' "$@" -e 'end tell'; }
press() { ax -e "click button \"$1\" of window 1" >/dev/null; }
# run AppleScript lines `$@` on the first element with role `$1` (and title `$2`, if any) of the window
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
# the endpoint box: focus it, select all, delete, type
set_url() {
  ax -e 'set focused of text field 1 of window 1 to true' >/dev/null
  sleep 0.2
  ax -e 'keystroke "a" using command down' -e 'delay 0.3' -e 'repeat 40 times' -e 'key code 51' -e 'end repeat' \
     -e 'delay 0.3' -e 'keystroke "'"$1"'"' >/dev/null
  expect "luna: event text-changed id=$URL text=\"$1\""
}
# the content origin (window 1's content top-left, in screen points): the Connect button's screen position minus its logical frame
origin() {
  bpos=$(ax -e 'set p to position of button "Connect" of window 1' -e '(item 1 of p as text) & " " & (item 2 of p as text)')
  set -- $(frame $CONNECT)
  echo "$(( ${bpos% *} - $1 )) $(( ${bpos#* } - $2 ))"
}
front() { osascript -e "$script" -e 'set frontmost to true' -e 'end tell' >/dev/null 2>&1 || true; sleep 0.2; }
# a real mouse click at the screen point $1 $2, retried (a click on a window that was not active yet can be lost)
real_click() {
  front
  "$tmp/input" click "$1" "$2"
}
click_frame() { # click_frame <id>: a real mouse click on the centre of a (statically placed) widget
  org=$(origin)
  set -- $org $(frame "$1")
  x=$(( $1 + $3 + $5 / 2 )); y=$(( $2 + $4 + $6 / 2 ))
  echo "note: click at $x,$y (origin $org, frame $3 $4 $5 $6)" >&2
  real_click "$x" "$y"
}
# a child of a scroll reports its frame relative to the scroll
click_in_scroll() { # click_in_scroll <scroll id> <child id> [<expected trace line>]
  org=$(origin)
  set -- $org $(frame "$1") $(frame "$2") "${3:-}"
  x=$(( $1 + $3 + $7 + $9 / 2 )); y=$(( $2 + $4 + $8 + ${10} / 2 ))
  echo "note: click in scroll at $x,$y (origin $org, scroll $3 $4 $5 $6, child $7 $8 $9 ${10})" >&2
  real_click "$x" "$y"
}
focus_notes() { ui AXTextArea '' -e 'set focused of e to true' >/dev/null; }
type_notes() {
  focus_notes
  sleep 0.3
  osascript -e "$script" -e "keystroke \"$1\"" -e 'end tell' >/dev/null
  i=0
  while [ "$i" -lt 30 ] && ! newlog | grep -qF "text=\"$1\""; do i=$((i+1)); sleep 0.1; done
  if ! newlog | grep -qF "text=\"$1\""; then
    echo 'note: typing did not reach the notes box; setting its AXValue instead' >&2
    ui AXTextArea '' -e "set value of e to \"$1\"" >/dev/null
  fi
}
close_app() {
  osascript -e "$script" -e 'click (first button of window 1 whose subrole is "AXCloseButton")' -e 'end tell' >/dev/null
  i=0
  while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 100 ]; do i=$((i+1)); sleep 0.1; done
  [ "$i" -lt 100 ] || fail 'Close did not stop the process'
  wait "$pid" || fail 'the app exited with an error'
  pid=
  expect 'luna: event close-requested window=0'
  expect 'luna: close'
}

echo '== boot: window, fixture server, data directory, no tray yet'
start_app
expect 'luna-fixture: http://127.0.0.1:'
expect "luna-data: $data/stream_workbench.json"
expect 'luna: patch set-title window=0 title="Stream Workbench - Idle"'
expect "luna: patch set-text id=$URL text=\"fixture\""
expect 'text="No saved session yet"'
expect 'luna: patch remove-tray'

echo '== SSE: Connect streams events into the VirtualList (NSURLSession)'
mark
press Connect
expect 'title="Stream Workbench - Connecting'
expect "luna: patch set-progress id=$PROGRESS value=0 indeterminate=true"
expect 'title="Stream Workbench - Streaming'
expect 'kind=label text="#1"'
expect "luna: patch set-text id=$LIST_COUNT text=\"8 of 8 rows\""
expect 'title="Stream Workbench - Done'
expect "luna: patch set-text id=$PROGRESS_TEXT text=\"8 events"
absent 'no error banner' 'The server answered'

echo '== selection: a row click fills the Inspector'
mark
row=$(grep -F 'kind=label text="#3"' "$log" | tail -n 1 | sed -E 's/.*parent=([0-9]+) .*/\1/')
[ -n "$row" ] || fail 'row #3 was not created'
click_in_scroll $LIST "$row"
i=0
while [ "$i" -lt 3 ] && ! newlog | grep -qF "luna: event clicked id=$row"; do
  sleep 1.5
  if newlog | grep -qF "luna: event clicked id=$row"; then break; fi
  echo 'note: the click was not reported; clicking again' >&2
  click_in_scroll $LIST "$row"
  i=$((i+1))
done
echo "note: events after the click:" >&2; newlog | grep -F 'luna: event' | tail -n 8 >&2 || true
expect "luna: event clicked id=$row"
expect 'text="#3 tick (sse)"'

echo '== 10,000 rows: a constant number of mounted rows'
mark
press '10,000 rows'
expect "luna: patch set-text id=$LIST_COUNT text=\"10000 of 10000 rows\""
sleep 0.5
rows=$(live_rows)
echo "mounted rows after the load: $rows"
[ "$rows" -gt 3 ] && [ "$rows" -lt 60 ] || fail "$rows mounted rows for a 10,000-row virtual list"

echo '== Tabs: Notes & Files, Settings & System'
mark
click_frame $TAB_NOTES
expect 'text="SESSION NOTES (saved in the data file)"'
expect 'kind=textarea'
mark
click_frame $TAB_SETTINGS
expect 'text="Show the system tray icon"'
expect "text=\"$data/stream_workbench.json\""

echo '== notes: typing marks the session dirty, Cmd+S writes the data file'
click_frame $TAB_NOTES
sleep 0.4
mark
type_notes 'ship it'
expect 'title="Stream Workbench - Done *"'
ax -e 'keystroke "s" using command down' >/dev/null
expect "luna: patch set-text id=$STATUS text=\"Saved to $data/stream_workbench.json\""
expect 'title="Stream Workbench - Done"'
[ -f "$data/stream_workbench.json" ] || fail 'the data file was not written'
grep -q 'ship it' "$data/stream_workbench.json" || fail 'the note is not in the data file'
if grep -q 'token' "$data/stream_workbench.json"; then fail 'the token must never be saved'; fi
[ ! -e "$data/stream_workbench.json.tmp" ] || fail 'the temporary file was left behind'
echo 'ok: the data file holds the note'

echo '== tray and notification (protocol v9): an NSStatusItem, and Notify from an unbundled binary'
click_frame $TAB_SETTINGS
sleep 0.4
mark
ax -e 'click checkbox "Show the system tray icon" of window 1' >/dev/null
expect 'luna: patch set-tray title="Luna" tooltip="Luna Stream Workbench" icon=true items=5'
expect 'text="Tray icon on (clicked 0 times)"'
mark
press 'Send test notification'
expect 'luna: patch notify title="Luna Stream Workbench" body="Test notification: '
sleep 0.5
kill -0 "$pid" 2>/dev/null || fail 'the app died on Notify (an unbundled binary has no notification centre)'
echo 'ok: the app survived Notify'
mark
ax -e 'click checkbox "Show the system tray icon" of window 1' >/dev/null
expect 'luna: patch remove-tray'
expect 'text="Tray icon off"'
mark
ax -e 'click checkbox "Show the system tray icon" of window 1' >/dev/null
expect 'luna: patch set-tray title="Luna"'

echo '== Stop: a never-ending stream is cancelled'
mark
set_url 'fixture:forever'
press Connect
expect 'title="Stream Workbench - Streaming'
expect 'luna: patch set-tray title="Luna" tooltip="Luna Stream Workbench - streaming"'
sleep 0.5
press Stop
expect 'title="Stream Workbench - Stopped'
expect "luna: patch set-text id=$STATUS text=\"Stopped the stream\""
absent 'no error banner for a cancel' 'Network error'

echo '== errors: an unusable endpoint shows a banner that can be dismissed'
mark
set_url 'ftp://example.com/feed'
press Connect
expect 'text="Only http and https URLs are supported."'
mark
press Dismiss
expect 'luna: patch remove id='

echo '== save, then close cleanly'
mark
set_url 'fixture'
ax -e 'keystroke "s" using command down' >/dev/null
expect "luna: patch set-text id=$STATUS text=\"Saved to $data/stream_workbench.json\""
grep -q '"tray": true' "$data/stream_workbench.json" || fail 'the tray preference is not saved'
close_app

echo '== restart: the data file restores the endpoint, notes and tray preference'
start_app
expect 'text="Loaded the saved session"'
expect "luna: patch set-text id=$URL text=\"fixture\""
expect 'luna: patch set-tray title="Luna"'
absent 'a fresh load is not dirty' 'Stream Workbench - Idle *'
click_frame $TAB_NOTES
expect 'ship it'

echo '== clean close'
close_app
echo 'macOS stream workbench end-to-end passed'
