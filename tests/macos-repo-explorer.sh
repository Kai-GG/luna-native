#!/bin/sh
# End-to-end check of the GitHub Repo Explorer (examples/repo_explorer, compiled
# from app.luna.tsx by luna-tsx) on AppKit through Accessibility automation
# (System Events). It runs against the app's own loopback fixture server
# (`--fixture`, no internet) and a temporary LUNA_DATA_DIR: boot -> HTTP fetch of
# the repository, its issues and the PNG avatar decoded by ImageIO -> pop-up
# buttons (sort, state filter) -> typed notes mark the window dirty -> Cmd+S
# writes the data file -> a cancelled slow request, a 404 and a 403 rate limit
# show banners -> Export writes a file -> clean close -> a second run restores
# the repository, notes, bookmarks and preferences.
# Needs Accessibility permission and an interactive user session.
#   moon build cmd/repo_explorer_macos --target native
#   sh tests/macos-repo-explorer.sh "$(pwd)/_build/native/debug/build/cmd/repo_explorer_macos/repo_explorer_macos.exe"
set -eu
exe=${1:?Pass the absolute path to repo_explorer_macos.exe}
here=$(cd "$(dirname "$0")" && pwd)
tmp=$(mktemp -d "${TMPDIR:-/tmp}/luna-repo-explorer.XXXXXX")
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

# ids of the statically mounted widgets (see app.luna.tsx)
REPO_INPUT=14; CANCEL=17; PROGRESS=18; AVATAR=23
STATE_SELECT=53; SORT_SELECT=54; ISSUE_COUNT=57; NOTES=63; DIRTY=68; STATUS=71

from=0
mark() { from=$(wc -l < "$log" 2>/dev/null || echo 0); }
newlog() { tail -n +"$((from + 1))" "$log"; }
fail() { echo "FAILED: $1" >&2; cat "$log" >&2; exit 1; }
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
count() { newlog | grep -cF -- "$1" || true; }

swiftc -O "$here/macos-input.swift" -o "$tmp/input"
"$tmp/input" source com.apple.keylayout.ABC || echo "warning: could not select the ABC layout" >&2

start_app() {
  : > "$log"
  from=0
  LUNA_DATA_DIR="$data" "$exe" --fixture --trace > "$log" 2>&1 &
  pid=$!
  i=0
  while [ "$i" -lt 200 ]; do
    if osascript -e "tell application \"System Events\" to get name of window 1 of (first process whose unix id is $pid)" 2>/dev/null | grep -q 'Repo Explorer'; then break; fi
    i=$((i+1)); sleep 0.1
  done
  [ "$i" -lt 200 ] || fail 'Window unavailable; check Accessibility permissions'
  script="tell application \"System Events\" to tell first process whose unix id is $pid"
}
ax() { osascript -e "$script" -e 'set frontmost to true' "$@" -e 'end tell'; }
press() { ax -e "click button \"$1\" of window 1" >/dev/null; }
# replace the text of the repository box: focus it, select all, type
set_repo() {
  ax -e 'set focused of text field 1 of window 1 to true' >/dev/null
  sleep 0.2
  # select all, then delete (and delete again, in case the select-all did not take: the field is short)
  ax -e 'keystroke "a" using command down' -e 'delay 0.3' -e 'repeat 40 times' -e 'key code 51' -e 'end repeat' \
     -e 'delay 0.3' -e 'keystroke "'"$1"'"' >/dev/null
  expect "luna: event text-changed id=$REPO_INPUT text=\"$1\""
}
# run AppleScript lines `$@` on the first element with role `$1` (and title `$2`, if any) of the window
# (the helper of tests/macos-app.sh: System Events cannot filter `entire contents` with `whose`)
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
focus_notes() { ui AXTextArea '' -e 'set focused of e to true' >/dev/null; }
# type into the notes box: real keystrokes first, the AXValue as a fallback
type_notes() {
  focus_notes
  sleep 0.3
  osascript -e "$script" -e "keystroke \"$1\"" -e 'end tell' >/dev/null
  i=0
  while [ "$i" -lt 30 ] && ! newlog | grep -qF "luna: event text-changed id=$NOTES text=\"$1\""; do i=$((i+1)); sleep 0.1; done
  if ! newlog | grep -qF "luna: event text-changed id=$NOTES text=\"$1\""; then
    echo 'note: typing did not reach the notes box; setting its AXValue instead' >&2
    ui AXTextArea '' -e "set value of e to \"$1\"" >/dev/null
  fi
}
# choose the item `$2` of the pop-up button whose current value is `$1`
choose() {
  ax -e "click (first pop up button of window 1 whose value is \"$1\")" -e 'delay 0.5' \
     -e "click menu item \"$2\" of menu 1 of (first pop up button of window 1 whose value is \"$1\")" >/dev/null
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

echo '== boot: window, fixture server, data directory'
start_app
expect 'luna-fixture: http://127.0.0.1:'
expect "luna-data: $data/repo_explorer.json"
expect 'text="No saved data yet"'
expect 'luna: patch set-title window=0 title="Repo Explorer - Kai-GG/luna-native"'

echo '== HTTP: repository, issues and the PNG avatar arrive without blocking the UI'
expect "luna: patch set-progress id=$PROGRESS value=0 indeterminate=true"
expect 'text="A fixture repository for Kai-GG/luna-native"'
expect 'text="1.2k"'
expect 'text="#14 Crash when resizing the window by ada"'
expect 'status badges: the leaf text padding reached the host (inset text in the pill)' ' opacity=1 padding=4'
expect "luna: patch set-text id=$ISSUE_COUNT text=\"4 of 4 issues\""
expect "luna: patch set-image id=$AVATAR source=encoded format=png bytes=79"
expect "luna: event image-decoded id=$AVATAR size=16x8"
expect "luna: patch set-progress id=$PROGRESS value=0 indeterminate=false"
expect 'text="Ready"'
absent 'no banner on success' 'Network error'

echo '== sort: choosing "Title A-Z" moves the rows in place'
mark
choose Newest 'Title A-Z'
expect "luna: event option-selected id=$SORT_SELECT index=2"
expect 'luna: patch move id='
absent 'nothing was created by the reorder' 'kind=row'
absent 'nothing was removed by the reorder' 'luna: patch remove'
expect 'title="Repo Explorer - Kai-GG/luna-native *"'
expect "luna: patch set-text id=$DIRTY text=\"Unsaved changes\""

echo '== state filter: "closed" fetches again with the new query'
mark
choose open closed
expect "luna: event option-selected id=$STATE_SELECT index=1"
expect 'text="#11 Fix a typo in the README by grace"'
expect "luna: patch set-text id=$ISSUE_COUNT text=\"3 of 3 issues\""

echo '== notes: typing marks the window dirty, Cmd+S writes the data file'
mark
type_notes 'ship it'
expect "luna: event text-changed id=$NOTES text=\"ship it\""
ax -e 'keystroke "s" using command down' >/dev/null
expect "luna: patch set-text id=$STATUS text=\"Saved to $data/repo_explorer.json\""
expect "luna: patch set-text id=$DIRTY text=\"All changes saved\""
[ -f "$data/repo_explorer.json" ] || fail 'the data file was not written'
grep -q 'ship it' "$data/repo_explorer.json" || fail 'the note is not in the data file'
grep -q 'Kai-GG/luna-native' "$data/repo_explorer.json" || fail 'the repository is not in the data file'
[ ! -e "$data/repo_explorer.json.tmp" ] || fail 'the temporary file was left behind'
echo 'ok: the data file holds the note and the last repository'

echo '== bookmark'
mark
press Bookmark
expect 'text="1. Kai-GG/luna-native"'
expect 'text="Bookmarked"'

echo '== cancel: a slow request is aborted and the UI stays responsive'
mark
set_repo slow/repo
press Refresh
expect "luna: patch set-progress id=$PROGRESS value=0 indeterminate=true"
expect "luna: patch set-enabled id=$CANCEL enabled=true"
sleep 0.5
press Cancel
expect "luna: patch set-text id=$STATUS text=\"Cancelled the request\""
expect "luna: patch set-progress id=$PROGRESS value=0 indeterminate=false"
absent 'no error banner for a cancel' 'Network error'

echo '== errors: 404 and a 403 rate limit show banners'
mark
set_repo missing/repo
press Refresh
expect 'text="Repository not found (HTTP 404)'
mark
set_repo limited/repo
press Refresh
expect 'text="GitHub API rate limit reached'

echo '== recover: a good repository clears the banner'
mark
set_repo moonbitlang/core
press Refresh
expect 'text="A fixture repository for moonbitlang/core"'
expect 'luna: patch remove id='

echo '== export: writes a notes file'
mark
type_notes 'core notes'
expect "luna: event text-changed id=$NOTES text=\"core notes\""
press 'Export notes'
expect "luna: patch set-text id=$STATUS text=\"Exported to $data/exports/"
ls "$data/exports" | grep -q . || fail 'no export file'
grep -rq 'core notes' "$data/exports" || fail 'the export does not hold the note'
echo 'ok: the export holds the note'

echo '== save, then close cleanly'
mark
press Save
expect "luna: patch set-text id=$STATUS text=\"Saved to $data/repo_explorer.json\""
grep -q 'core notes' "$data/repo_explorer.json" || fail 'the second note is not saved'
close_app

echo '== restart: the data file restores repository, notes, bookmarks and preferences'
start_app
expect 'luna: patch set-title window=0 title="Repo Explorer - moonbitlang/core"'
expect 'text="Loaded '
expect 'text="A fixture repository for moonbitlang/core"'
expect 'text="1. Kai-GG/luna-native"'
expect 'core notes'
expect "luna: patch set-selected id=$SORT_SELECT index=2"
expect "luna: patch set-selected id=$STATE_SELECT index=1"
absent 'a fresh load is not dirty' 'Unsaved changes'

echo '== reload: an edit of the file on disk is picked up without a restart'
python3 - "$data/repo_explorer.json" <<'PY'
import json, sys
p = sys.argv[1]
d = json.load(open(p))
d["notes"] = {"moonbitlang/core": "edited outside"}
json.dump(d, open(p, "w"))
PY
mark
press Reload
expect 'edited outside'

echo '== clean close'
close_app
echo 'macOS repo explorer end-to-end passed'
