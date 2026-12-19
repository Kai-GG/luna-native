#!/bin/sh
# End-to-end check of Luna AI Chat (examples/ai_chat, compiled from 7 .luna.tsx
# modules by luna-tsx) on GTK 3 with real X11 input from xdotool, against its
# built-in loopback fixture server (`--fixture`) and a temporary LUNA_DATA_DIR:
#   boot (main + Settings secondary window) -> Demo streaming Markdown ->
#   Command Palette <Modal> (Ctrl+K / Escape) -> Mode <Popover> ->
#   <Tree> session switch -> Inspector <Tabs> + <Table> sort ->
#   2,000 variable-height messages with bounded mounted rows (<= 50) ->
#   Ctrl+S JSON persistence -> clean exit with zero whole-tree rebuilds.
#
# Run under xvfb-run:
#   moon build cmd/ai_chat --target native
#   xvfb-run -a -s '-screen 0 1280x1024x24' sh tests/gtk-ai-chat.sh
set -eu
exe="${1:-_build/native/debug/build/cmd/ai_chat/ai_chat.exe}"
here="$(dirname "$0")"
data="$(mktemp -d)"
log="$(mktemp)"
pid=""
cleanup() { [ -n "$pid" ] && kill "$pid" 2>/dev/null || true; rm -rf "$log" "$data"; }
trap cleanup EXIT HUP INT TERM

step() { echo "== $*"; }
from=0
mark() { from=$(wc -l < "$log"); }
newlog() { tail -n +"$((from + 1))" "$log"; }
fail() {
  echo "FAILED: $1" >&2
  [ -n "${LUNA_KEEP_LOG:-}" ] && cp "$log" "$LUNA_KEEP_LOG"
  tail -n 120 "$log" >&2
  exit 1
}
expect() { # expect <description> <fixed string> [count]
  want="${3:-1}"
  i=0
  while [ "$i" -lt 100 ]; do
    got=$(newlog | grep -cF -- "$2" || true)
    [ "$got" -ge "$want" ] && { echo "ok: $1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  fail "$1 (wanted $want x '$2')"
}
expect_re() { # expect_re <description> <extended regex>
  i=0
  while [ "$i" -lt 100 ]; do
    newlog | grep -qE -- "$2" && { echo "ok: $1"; return 0; }
    i=$((i+1)); sleep 0.1
  done
  fail "$1 (no line matching '$2')"
}
count_all() { grep -cF -- "$1" "$log" || true; }
id_of() { grep '^luna-ids:' "$log" | head -n 1 | tr ' ' '\n' | sed -n "s/^$1=//p"; }
frame() { grep -F "luna: frame id=$1 " "$log" | tail -n 1 | sed -E 's/.* x=(-?[0-9]+) y=(-?[0-9]+) w=([0-9]+) h=([0-9]+).*/\1 \2 \3 \4/'; }
viewport_h() { grep -F "luna: viewport " "$log" | head -n 1 | sed -E 's/.* viewport [0-9]+x([0-9]+).*/\1/'; }
menubar_px() {
  wh=$(xwininfo -id "$win" | awk '/Height:/ {print $2}')
  off=$(( wh - $(viewport_h) ))
  [ "$off" -ge 0 ] && echo "$off" || echo 0
}
center() { set -- $(frame "$1"); echo "$(( $1 + $3 / 2 )) $(( $2 + $4 / 2 + $(menubar_px) ))"; }
click() { xdotool mousemove --window "$win" $(center "$1"); sleep 0.05; xdotool click 1; }
click_in_scroll() { # click_in_scroll <scroll id> <child id>
  set -- $(frame "$1") $(frame "$2")
  xdotool mousemove --window "$win" "$(( $1 + $5 + $7 / 2 ))" "$(( $2 + $6 + $8 / 2 + $(menubar_px) ))"
  sleep 0.05
  xdotool click 1
}
label_id() { grep -F "kind=label text=\"$1\"" "$log" | tail -n 1 | sed -E 's/.*patch create id=([0-9]+) .*/\1/'; }
label_parent() { grep -F "kind=label text=\"$1\"" "$log" | tail -n 1 | sed -E 's/.*parent=([0-9]+) .*/\1/'; }

GTK_IM_MODULE=gtk-im-context-simple \
  NO_AT_BRIDGE=1 \
  LUNA_DATA_DIR="$data" \
  LUNA_DISABLE_NOTIFY=1 \
  LUNA_DISABLE_EXTERNAL_OPEN=1 \
  "$exe" --trace --fixture > "$log" 2>&1 &
pid=$!

step 'boot: main window + secondary Settings window + fixture servers'
expect 'ids announced' 'luna-ids:'
expect 'HTTP SSE fixture server ready' 'luna-fixture-http: http://127.0.0.1:'
expect 'WebSocket fixture server ready' 'luna-fixture-ws: ws://127.0.0.1:'
expect 'secondary Settings window opened' 'title="Settings — Luna AI Chat"'

i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name '^Luna AI Chat — ' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "${win:-}" ] || fail 'main window did not appear'
xdotool windowraise "$win" 2>/dev/null || true
xdotool windowactivate --sync "$win" 2>/dev/null || xdotool windowfocus "$win" || true
sleep 0.4

chat_list=$(id_of chat_list)
demo_btn=$(id_of demo_btn)
bench_btn=$(id_of bench_btn)
mode_pop_btn=$(id_of mode_pop_btn)
workspace_tree=$(id_of workspace_tree)
status_flash=$(id_of status_flash)
chat_inner=$((chat_list + 1))

expect 'welcome Markdown rendered' 'text="Welcome to Luna AI Chat"'

step 'Demo streaming Markdown: dynamic growth + completion'
mark
click "$demo_btn"
expect 'demo stream completed' 'Stream finished ('
expect 'streamed Markdown heading mounted' 'Key v0.6.0 Capabilities'

step 'Command Palette <Modal>: Ctrl+K opens, Escape closes'
mark
xdotool windowfocus "$win" || true
xdotool key ctrl+k
expect 'Command Palette modal opened' 'text="New AI Session"'
xdotool key Escape
expect 'Command Palette closed on Escape' 'patch remove id='

step 'Mode <Popover>: opens anchored to mode button, Escape closes'
mark
click "$mode_pop_btn"
expect 'Mode popover opened' 'text="Transport Mode"'
xdotool key Escape
expect 'Mode popover closed on Escape' 'patch remove id='

step '<Tree>: clicking OpenAI SSE Lab switches active session'
mark
sse_row=$(label_parent 'OpenAI SSE Lab')
[ -n "$sse_row" ] || fail 'OpenAI SSE Lab tree row not found'
click_in_scroll $((workspace_tree + 1)) "$sse_row"
expect 'switched chat title to OpenAI SSE Lab' 'text="OpenAI SSE Lab"'

step '<Tabs> + <Table>: open Metrics Table tab and sort by ms column'
mark
metrics_tab=$(label_parent 'Metrics Table')
[ -n "$metrics_tab" ] || fail 'Metrics Table tab not found'
click "$metrics_tab"
expect 'Metrics Table header mounted' 'kind=label text="Type"'
ms_hdr=$(label_parent 'ms')
[ -n "$ms_hdr" ] || fail 'ms column header not found'
click "$ms_hdr"
expect 'Metrics Table sorted ascending by latency' 'Sort: latency:asc'

step '2,000 variable-height messages benchmark: bounded mounted rows (<= 50)'
mark
click "$bench_btn"
expect 'loaded 2,000 messages' '2000 msgs'
sleep 0.5
live_rows=$(awk -v p="parent=$chat_inner" '
  index($0, "luna: patch create ") && index($0, p) { sub("id=","",$4); rows[$4]=1; n++ }
  index($0, "luna: patch remove ") { sub("id=","",$4); if ($4 in rows) { delete rows[$4]; n-- } }
  END { print n+0 }' "$log")
[ "$live_rows" -ge 1 ] && [ "$live_rows" -le 50 ] || fail "expected 1..50 live mounted rows at 2,000 messages, got $live_rows"
echo "ok: $live_rows live mounted rows in chat VirtualList (out of 2,000 variable-height messages)"

step 'Persistence: Ctrl+S writes ai_chat.json to temp LUNA_DATA_DIR'
mark
xdotool windowfocus "$win" || true
xdotool key ctrl+s
expect 'saved workspace status' 'Saved workspace to'
test -s "$data/ai_chat.json" || fail 'ai_chat.json was not written'
grep -q '"conversations"' "$data/ai_chat.json" || fail 'ai_chat.json missing conversations'
echo 'ok: ai_chat.json written cleanly'

step 'Verify zero whole-tree rebuilds and clean shutdown'
[ "$(count_all 'parent=0 index=0 kind=column')" = 1 ] || fail 'main window root column was created more than once'
echo 'ok: main window mounted once with zero whole-tree rebuilds'

python3 "$here/x11-close.py" "$win" || kill -TERM "$pid" 2>/dev/null || true
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 50 ]; do
  i=$((i+1)); sleep 0.1
done
if kill -0 "$pid" 2>/dev/null; then
  kill "$pid" 2>/dev/null || true
  fail 'process did not exit cleanly after WM_DELETE_WINDOW'
fi
wait "$pid" || true
pid=""
echo 'ok: Luna AI Chat GTK E2E passed'
