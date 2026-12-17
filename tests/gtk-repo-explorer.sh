#!/bin/sh
# End-to-end check of the GitHub Repo Explorer (examples/repo_explorer, compiled
# from app.luna.tsx by luna-tsx) on GTK 3 with real X11 input from xdotool,
# against the app's own loopback fixture server (`--fixture`: no internet) and a
# temporary LUNA_DATA_DIR:
#   boot -> HTTP fetch of the repository and its issues -> the owner's PNG
#   avatar decoded by GdkPixbuf and painted -> Select / Slider / keyed reorder
#   -> typed notes mark the window dirty -> Ctrl+S writes the data file ->
#   a cancelled slow request, a 404 and a 403 rate limit show banners ->
#   Export writes a file -> clean close -> a second run restores everything.
# Run under xvfb-run or an existing X11 display:
#   moon build cmd/repo_explorer --target native
#   xvfb-run -a sh tests/gtk-repo-explorer.sh
set -eu
exe="${1:-_build/native/debug/build/cmd/repo_explorer/repo_explorer.exe}"
here="$(dirname "$0")"
data="$(mktemp -d)"
log="$(mktemp)"
pid=""
cleanup() { [ -n "$pid" ] && kill "$pid" 2>/dev/null || true; rm -rf "$log" "$data"; }
trap cleanup EXIT HUP INT TERM

# ids of the statically mounted widgets (see app.luna.tsx; dynamic rows live
# in the 0x40000000 range)
REPO_INPUT=14; REFRESH=16; CANCEL=17; PROGRESS=18; AVATAR=23; REPO_NAME=25
BOOKMARK=45; STATE_SELECT=53; SORT_SELECT=54; LIMIT_SLIDER=55; LIMIT_NOTE=56
ISSUE_COUNT=57; NOTES=63; SAVE=65; RELOAD=66; EXPORT=67; DIRTY=68; STATUS=71

step() { echo "== $*"; }
from=0
mark() { from=$(wc -l < "$log"); }
newlog() { tail -n +"$((from + 1))" "$log"; }
fail() { echo "FAILED: $1" >&2; cat "$log" >&2; exit 1; }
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
pix() { set -- "$2" "$3" $(frame "$1"); echo "$(( $3 + $1 )),$(( $4 + $2 + $(menubar_px) ))"; }
click() { xdotool mousemove --window "$win" $(center "$1") click "${2:-1}"; }
settle() { sleep "${1:-0.3}"; }

start_app() {
  : > "$log"
  from=0
  LUNA_DATA_DIR="$data" GTK_IM_MODULE=gtk-im-context-simple NO_AT_BRIDGE=1 \
    "$exe" --fixture --trace > "$log" 2>&1 &
  pid=$!
  i=0
  while [ "$i" -lt 100 ]; do
    win=$(xdotool search --name '^Repo Explorer' 2>/dev/null | head -n 1 || true)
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

step 'boot: window, fixture server, data directory'
mark
start_app
expect 'the fixture server announced itself' 'luna-fixture: http://127.0.0.1:'
base=$(grep -F 'luna-fixture: ' "$log" | head -n 1 | sed -E 's/^luna-fixture: //')
expect 'the data file location is under LUNA_DATA_DIR' "luna-data: $data/repo_explorer.json"
expect 'no data file yet: defaults' 'text="No saved data yet"'
expect 'window titled with the first preset' 'luna: patch set-title window=0 title="Repo Explorer - Kai-GG/luna-native"'

step 'HTTP: repository, issues and the PNG avatar arrive without blocking the UI'
expect 'loading state shown' "luna: patch set-progress id=$PROGRESS value=0 indeterminate=true"
expect 'description from the API' 'text="A fixture repository for Kai-GG/luna-native"'
expect 'stars card' 'text="1.2k"'
expect 'issue rows created' 'text="#14 Crash when resizing the window by ada"'
expect 'issue count' "luna: patch set-text id=$ISSUE_COUNT text=\"4 of 4 issues\""
expect 'avatar placeholder decoded' "luna: event image-decoded id=$AVATAR size=8x8"
expect 'PNG avatar sent' "luna: patch set-image id=$AVATAR source=encoded format=png bytes=79"
expect 'PNG avatar decoded by GdkPixbuf' "luna: event image-decoded id=$AVATAR size=16x8"
expect 'loading finished' "luna: patch set-progress id=$PROGRESS value=0 indeterminate=false"
expect 'status Ready' 'text="Ready"'
absent 'no banner on success' 'Network error'

step 'pixels: the avatar is really painted (left red, right blue)'
if command -v xwd >/dev/null 2>&1; then
  sleep 0.6
  python3 "$here/xwd_check.py" "$win" "$(pix $AVATAR 10 36)=ff0000:4" "$(pix $AVATAR 62 36)=0000ff:4" >/dev/null \
    || { python3 "$here/xwd_check.py" "$win" "$(pix $AVATAR 10 36)=ff0000:4" "$(pix $AVATAR 62 36)=0000ff:4" >&2 || true; fail 'avatar pixels'; }
  echo 'ok: avatar pixels'
elif [ -n "${LUNA_REQUIRE_PIXELS:-}" ]; then
  fail 'xwd is not installed but LUNA_REQUIRE_PIXELS is set'
else
  echo 'skip: xwd not installed'
fi

step 'padding: a status badge keeps its text inside its pill (4px padding reached the host)'
expect 'badge style carries the padding' 'luna: patch set-visual id=41 ' 1
if grep -F 'luna: patch set-visual id=41 ' "$log" | head -n 1 | grep -qF ' padding=4'; then echo 'ok: padding=4 in the protocol'; else fail 'the badge padding did not reach the host'; fi
if command -v xwd >/dev/null 2>&1; then
  set -- $(frame 41)
  if python3 "$here/xwd_inset.py" "$win" "$1" "$(( $2 + $(menubar_px) ))" "$3" "$4" 4; then echo 'ok: badge text is inset in its pill'; else fail 'badge text is not inset in its pill'; fi
fi

step 'sort: choosing "Title A-Z" moves the rows in place'
mark
click $SORT_SELECT; settle 0.4
xdotool key Down Down; sleep 0.1; xdotool key Return
expect 'sort chosen' "luna: event option-selected id=$SORT_SELECT index=2"
expect 'rows moved' 'luna: patch move id='
absent 'nothing was created by the reorder' 'kind=row'
absent 'nothing was removed by the reorder' 'luna: patch remove'
expect 'window is now dirty' 'title="Repo Explorer - Kai-GG/luna-native *"'
expect 'dirty note' "luna: patch set-text id=$DIRTY text=\"Unsaved changes\""

step 'slider: "Show N" follows and filters the issues'
mark
click $LIMIT_SLIDER; settle 0.2
xdotool key Home
expect 'minimum limit' "luna: patch set-text id=$LIMIT_NOTE text=\"Show 5\""
xdotool key Right Right
expect 'two steps' "luna: patch set-text id=$LIMIT_NOTE text=\"Show 15\""

step 'state filter: "closed" fetches again with the new query'
mark
click $STATE_SELECT; settle 0.4
xdotool key Down; sleep 0.1; xdotool key Return
expect 'filter chosen' "luna: event option-selected id=$STATE_SELECT index=1"
expect 'closed issue shown' 'text="#11 Fix a typo in the README by grace"'
expect 'count follows' "luna: patch set-text id=$ISSUE_COUNT text=\"3 of 3 issues\""

step 'notes: typing marks the window dirty, Ctrl+S writes the data file'
mark
click $NOTES; settle 0.3
xdotool type --delay 40 'ship it'
expect 'notes typed' "luna: event text-changed id=$NOTES text=\"ship it\""
click $STATUS; settle 0.2
xdotool key ctrl+s
expect 'saving' "luna: patch set-text id=$STATUS text=\"Saved to $data/repo_explorer.json\""
expect 'window clean again' 'title="Repo Explorer - Kai-GG/luna-native"'
expect 'dirty note cleared' "luna: patch set-text id=$DIRTY text=\"All changes saved\""
[ -f "$data/repo_explorer.json" ] || fail 'the data file was not written'
grep -q 'ship it' "$data/repo_explorer.json" || fail 'the note is not in the data file'
grep -q 'Kai-GG/luna-native' "$data/repo_explorer.json" || fail 'the repository is not in the data file'
[ ! -e "$data/repo_explorer.json.tmp" ] || fail 'the temporary file was left behind'
echo 'ok: the data file holds the note and the last repository'

step 'bookmark: right-click the repository name'
mark
click $REPO_NAME 3; sleep 0.5
xdotool key Down; sleep 0.15; xdotool key Return
expect 'a bookmark row appeared' 'text="1. Kai-GG/luna-native"'
expect 'badge says bookmarked' 'text="Bookmarked"'

step 'Mod+L focuses the repository box'
mark
click $STATUS; settle 0.2
xdotool key ctrl+l
expect 'focus requested' "luna: patch focus id=$REPO_INPUT"

step 'cancel: a slow request is aborted and the UI stays responsive'
mark
click $REPO_INPUT; settle 0.2
xdotool key ctrl+a; xdotool type --delay 30 'slow/repo'
expect 'repository typed' "luna: event text-changed id=$REPO_INPUT text=\"slow/repo\""
click $REFRESH
expect 'loading started' "luna: patch set-progress id=$PROGRESS value=0 indeterminate=true"
expect 'cancel enabled' "luna: patch set-enabled id=$CANCEL enabled=true"
expect 'title follows the target' 'title="Repo Explorer - slow/repo'
settle 0.5
click $CANCEL
expect 'cancelled' "luna: patch set-text id=$STATUS text=\"Cancelled the request\""
expect 'progress stopped' "luna: patch set-progress id=$PROGRESS value=0 indeterminate=false"
expect 'cancel disabled again' "luna: patch set-enabled id=$CANCEL enabled=false"
absent 'no error banner for a cancel' 'Network error'

step 'errors: 404 and a 403 rate limit show banners'
mark
click $REPO_INPUT; settle 0.2
xdotool key ctrl+a; xdotool type --delay 30 'missing/repo'
click $REFRESH
expect '404 banner' 'text="Repository not found (HTTP 404)'
mark
click $REPO_INPUT; settle 0.2
xdotool key ctrl+a; xdotool type --delay 30 'limited/repo'
click $REFRESH
expect 'rate-limit banner' 'text="GitHub API rate limit reached'
mark
click $REPO_INPUT; settle 0.2
xdotool key ctrl+a; xdotool type --delay 30 'garbage/repo'
click $REFRESH
expect 'undecodable response banner' 'text="Unexpected response from the server'

step 'recover: Mod+R reloads a good repository and clears the banner'
mark
click $REPO_INPUT; settle 0.2
xdotool key ctrl+a; xdotool type --delay 30 'moonbitlang/core'
click $STATUS; settle 0.2
xdotool key ctrl+r
expect 'repository loaded' 'text="A fixture repository for moonbitlang/core"'
expect 'banner removed' 'luna: patch remove id='

step 'export: writes a notes file'
mark
click $NOTES; settle 0.3
xdotool type --delay 40 'core notes'
click $EXPORT
expect 'export reported' "luna: patch set-text id=$STATUS text=\"Exported to $data/exports/"
ls "$data/exports" | grep -q . || fail 'no export file'
grep -rq 'core notes' "$data/exports" || fail 'the export does not hold the note'
echo 'ok: the export holds the note'

step 'save, then close cleanly'
mark
click $STATUS; settle 0.2
xdotool key ctrl+s
expect 'saved' "luna: patch set-text id=$STATUS text=\"Saved to $data/repo_explorer.json\""
grep -q 'core notes' "$data/repo_explorer.json" || fail 'the second note is not saved'
close_app

step 'restart: the data file restores repository, notes, bookmarks and preferences'
mark
start_app
expect 'last repository restored' 'luna: patch set-title window=0 title="Repo Explorer - moonbitlang/core"'
expect 'the file was read' 'text="Loaded '
expect 'its description was fetched' 'text="A fixture repository for moonbitlang/core"'
expect 'bookmarks restored' 'text="1. Kai-GG/luna-native"'
expect 'the note restored' 'core notes'
expect 'sort preference restored' "luna: patch set-selected id=$SORT_SELECT index=2"
expect 'state filter restored' "luna: patch set-selected id=$STATE_SELECT index=1"
absent 'a fresh load is not dirty' 'Unsaved changes'

step 'reload: an edit of the file on disk is picked up without a restart'
python3 - "$data/repo_explorer.json" <<'PY'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
d["notes"] = {"moonbitlang/core": "edited outside"}
json.dump(d, open(p, "w"))
PY
mark
click $RELOAD
expect 'reloaded' 'edited outside'

step 'clean close'
mark
close_app
echo 'GTK repo explorer end-to-end passed'
