#!/bin/sh
# End-to-end check of Luna AI Chat (examples/ai_chat, compiled from 7 .luna.tsx
# modules by luna-tsx) on AppKit through Accessibility automation (System Events).
# Runs against the app's own loopback fixture servers (`--fixture`, no internet)
# and a temporary LUNA_DATA_DIR:
#   boot (main + Settings secondary window) -> Demo streaming Markdown (and
#   Notify survival) -> Command Palette <Modal> -> Mode <Popover> ->
#   Save JSON persistence -> 2,000 variable-height messages with bounded mounted
#   rows (<= 50) -> clean close with zero whole-tree rebuilds.
#
# Caller may set LUNA_DISABLE_NOTIFY=1 (used in release.yml for the bundled
# .app so notifications do not hit the runner's notification centre; left unset
# in ci.yml so the unbundled binary path is also covered).
#
# Needs Accessibility permission and an interactive user session.
#   moon build cmd/ai_chat_macos --target native
#   sh tests/macos-ai-chat.sh "$(pwd)/_build/native/debug/build/cmd/ai_chat_macos/ai_chat_macos.exe"
set -eu
exe=${1:?Pass the absolute path to ai_chat_macos.exe or Luna AI Chat.app/Contents/MacOS/luna-ai-chat}
tmp=$(mktemp -d "${TMPDIR:-/tmp}/luna-ai-chat.XXXXXX")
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

from=0
mark() { from=$(wc -l < "$log" 2>/dev/null || echo 0); }
newlog() { tail -n +"$((from + 1))" "$log"; }
fail() { echo "FAILED: $1" >&2; tail -n 150 "$log" >&2; exit 1; }
expect() { # expect <description> <fixed string> [min count]
  want=${3:-1}
  i=0
  while [ "$i" -lt 150 ]; do
    if [ "$(newlog | grep -cF -- "$2" || true)" -ge "$want" ]; then echo "ok: $1"; return 0; fi
    i=$((i+1)); sleep 0.1
  done
  fail "$1 (wanted $want x '$2')"
}
count_all() { grep -cF -- "$1" "$log" || true; }
id_of() { grep '^luna-ids:' "$log" | head -n 1 | tr ' ' '\n' | sed -n "s/^$1=//p"; }

LUNA_DATA_DIR="$data" \
  LUNA_DISABLE_EXTERNAL_OPEN=1 \
  "$exe" --trace --fixture > "$log" 2>&1 &
pid=$!

echo '== boot: main window + secondary Settings window + fixture servers'
expect 'ids announced' 'luna-ids:'
expect 'HTTP SSE fixture server ready' 'luna-fixture-http: http://127.0.0.1:'
expect 'WebSocket fixture server ready' 'luna-fixture-ws: ws://127.0.0.1:'
expect 'secondary Settings window opened' 'title="Settings — Luna AI Chat"'
expect 'welcome Markdown rendered' 'text="Welcome to Luna AI Chat"'

i=0
while [ "$i" -lt 200 ]; do
  if osascript -e "tell application \"System Events\" to get name of every window of (first process whose unix id is $pid)" 2>/dev/null | grep -q 'Luna AI Chat'; then break; fi
  i=$((i+1)); sleep 0.1
done
[ "$i" -lt 200 ] || fail 'Main window unavailable; check Accessibility permissions'

script="tell application \"System Events\" to tell first process whose unix id is $pid"
osascript -e "$script" -e 'set frontmost to true' \
  -e 'set w to first window whose name starts with "Luna AI Chat"' \
  -e 'perform action "AXRaise" of w' \
  -e 'set position of w to {40, 40}' \
  -e 'end tell' >/dev/null 2>&1 || true
sleep 0.5

press_btn() { # press_btn <button title> inside the main Luna AI Chat window
  title="$1"
  osascript -e "$script" \
    -e 'set frontmost to true' \
    -e 'set w to first window whose name starts with "Luna AI Chat"' \
    -e 'set hit to false' \
    -e 'set els to entire contents of w' \
    -e 'repeat with e in els' \
    -e 'try' \
    -e "if role of e is \"AXButton\" and title of e is \"$title\" then" \
    -e 'click e' \
    -e 'set hit to true' \
    -e 'end if' \
    -e 'end try' \
    -e 'if hit then exit repeat' \
    -e 'end repeat' \
    -e "if not hit then error \"button not found: $title\"" \
    -e 'end tell' >/dev/null
}

chat_list=$(id_of chat_list)
[ -n "$chat_list" ] || fail 'chat_list id not announced'
chat_inner=$((chat_list + 1))

echo '== Demo streaming Markdown: dynamic growth + completion + Notify survival'
mark
press_btn 'Demo'
expect 'demo stream completed' 'Stream finished ('
expect 'streamed Markdown heading mounted' 'Key v0.6.0 Capabilities'
sleep 0.3
kill -0 "$pid" 2>/dev/null || fail 'the app died after Demo stream / Notify'
echo 'ok: process survived Demo stream and Notify'

echo '== Command Palette <Modal>: Cmd+K button opens, Close button dismisses'
mark
press_btn 'Cmd+K'
expect 'Command Palette modal opened' 'text="New AI Session"'
mark
press_btn 'Close'
expect 'Command Palette modal closed' 'patch remove id='

echo '== Mode <Popover>: opens anchored to mode button, picking preset closes'
mark
press_btn 'Demo Mode'
expect 'Mode popover opened' 'text="Transport Mode"'
mark
press_btn 'gpt-4o-mini'
expect 'Model preset selected' 'Selected model gpt-4o-mini'
expect 'Mode popover closed' 'patch remove id='

echo '== Persistence: Save writes ai_chat.json to temp LUNA_DATA_DIR'
mark
press_btn 'Save'
expect 'saved workspace status' 'Saved workspace to'
test -s "$data/ai_chat.json" || fail 'ai_chat.json was not written'
grep -q '"conversations"' "$data/ai_chat.json" || fail 'ai_chat.json missing conversations'
echo 'ok: ai_chat.json written cleanly'

echo '== 2,000 variable-height messages benchmark: bounded mounted rows (<= 50)'
mark
press_btn '2k Msgs'
expect 'loaded 2,000 messages' '2000 msgs'
sleep 0.5
live_rows=$(awk -v p="parent=$chat_inner" '
  index($0, "luna: patch create ") && index($0, p) { sub("id=","",$4); rows[$4]=1; n++ }
  index($0, "luna: patch remove ") { sub("id=","",$4); if ($4 in rows) { delete rows[$4]; n-- } }
  END { print n+0 }' "$log")
[ "$live_rows" -ge 1 ] && [ "$live_rows" -le 50 ] || fail "expected 1..50 live mounted rows at 2,000 messages, got $live_rows"
echo "ok: $live_rows live mounted rows in chat VirtualList (out of 2,000 variable-height messages)"

echo '== Verify zero whole-tree rebuilds and clean shutdown'
[ "$(count_all 'parent=0 index=0 kind=column')" = 1 ] || fail 'main window root column was created more than once'
echo 'ok: main window mounted once with zero whole-tree rebuilds'

mark
osascript -e "$script" \
  -e 'set w to first window whose name starts with "Luna AI Chat"' \
  -e 'click (first button of w whose subrole is "AXCloseButton")' \
  -e 'end tell' >/dev/null
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 100 ]; do i=$((i+1)); sleep 0.1; done
[ "$i" -lt 100 ] || fail 'Close did not stop the process'
wait "$pid" || fail 'the app exited with an error'
pid=
expect 'primary window close requested' 'luna: event close-requested window=0'
expect 'host closed cleanly' 'luna: close'
echo 'ok: Luna AI Chat macOS E2E passed'
