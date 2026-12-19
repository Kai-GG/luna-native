#!/bin/sh
# End-to-end check of v0.6.0 Wave 2A on GTK 3 with real X11 input from xdotool:
# the TSX app of tests/gtk_wave2a (a variable-height VirtualList of 10,000 rows,
# Markdown with a link and a code block, a sortable Table, a Tree, a focusable
# row with key shortcuts and a Modal). Run under xvfb-run:
#   moon build tests/gtk_wave2a --target native
#   xvfb-run -a sh tests/gtk-wave2a-v060.sh
# The point: only a window of rows is ever a native widget however far the
# variable-height list is scrolled, scrollToIndex / scrollToEnd / stickToBottom
# move it, widgets react to real clicks and keys, and every change arrives as
# small patches (the root is never re-created).
set -eu
exe="${1:-_build/native/debug/build/tests/gtk_wave2a/gtk_wave2a.exe}"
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
# id of the (last created) node showing a label text, and of its parent
label_id() { grep -F "kind=label text=\"$1\"" "$log" | tail -n 1 | sed -E 's/.*patch create id=([0-9]+) .*/\1/'; }
label_parent() { grep -F "kind=label text=\"$1\"" "$log" | tail -n 1 | sed -E 's/.*parent=([0-9]+) .*/\1/'; }
# a node inside a scroll container is framed relative to the content: click it
# at (container origin + its frame centre), valid while the container is unscrolled
click_in() { # click_in <scroll container id> <node id>
  set -- $(frame "$1") $(frame "$2")
  xdotool mousemove --window "$win" $(( ($1 + $5 + $7 / 2) * S )) $(( ($2 + $6 + $8 / 2) * S ))
  sleep 0.05
  xdotool click 1
}
click_at() { xdotool mousemove --window "$win" $(center "$1"); sleep 0.05; xdotool click 1; }
# native widgets of dynamic (runtime-ID) nodes that are alive: creates minus removes
live() {
  c=$(count_re 'patch create id=1[0-9]{9} ')
  r=$(count_re 'patch remove id=1[0-9]{9}')
  echo $((c - r))
}

i=0
while [ "$i" -lt 100 ]; do
  win=$(xdotool search --name '^Luna Wave2A v060$' 2>/dev/null | head -n 1 || true)
  [ -n "$win" ] && break
  i=$((i+1)); sleep 0.1
done
[ -n "${win:-}" ] || fail 'window did not appear'
xdotool windowfocus "$win" || true
expect 'ids announced' 'ids status='
status=$(id_of status); jump=$(id_of jump); end=$(id_of end); grow=$(id_of grow); modal_btn=$(id_of modal_btn)
log_id=$(id_of log); table=$(id_of table); tree=$(id_of tree); focus_row=$(id_of focus_row)
name_head=$((table + 4)); age_head=$((table + 7))

step 'mount: a window of the variable-height list, never all 10,000 rows'
expect_re 'row 0 is mounted' 'kind=label text="msg 0"'
grep -F "luna: frame id=$log_id " "$log" | tail -n 1 | grep -qF 'content=624x339986' || fail 'extent is not 3333 * 102 + 20 = 339986'
echo 'ok: content height is 339986 for 10,000 rows of 20/34/48px'
sleep 1
n0=$(live)
# the list, the Markdown blocks, the Table and Tree rows: a few dozen each
[ "$n0" -ge 20 ] && [ "$n0" -le 150 ] || fail "expected between 20 and 150 live dynamic nodes after mount, got $n0"
echo "ok: $n0 live dynamic nodes after mount (not 10,000)"

step 'scrollToIndex: Jump brings row 9000 into view'
click_at "$jump"
expect "the app asked to scroll to row 9000's offset" "luna: patch scroll-to id=$log_id x=0 y=306000"
expect 'row 9000 is mounted' 'kind=label text="msg 9000"'
sleep 0.5
n=$(live)
[ "$n" -le $((n0 + 20)) ] || fail "live dynamic nodes grew from $n0 to $n after the jump"
echo "ok: $n live dynamic nodes after the jump"

step 'scrollToEnd and stickToBottom: the list follows rows appended at the end'
click_at "$end"
expect_re 'scrolled to the end' "luna: patch scroll-to id=$log_id x=0 y=3398[0-9]{2}"
expect 'the last row is mounted' 'kind=label text="msg 9999"'
click_at "$grow"
expect_re 'the list followed the 40 new rows' "luna: patch scroll-to id=$log_id x=0 y=34[0-9]{4}"
expect 'the new last row is mounted' 'kind=label text="msg 10039"'

step 'Markdown: a click on the link reaches onLinkClick, Copy reaches onCopyCode'
link=$(label_id 'the site')
[ -n "$link" ] || fail 'link label not created'
click_at "$link"
expect "link handler ran" "luna: patch set-text id=$status text=\"link https://example.com "
absent 'the link did not open anything' 'open-external'
copy=$(label_id 'Copy')
click_at "$copy"
expect "copy handler ran" 'copied fn main { } '

step 'Table: header clicks cycle the sort, a row click selects'
click_at "$name_head"
expect 'ascending' 'sort name:asc '
click_at "$name_head"
expect 'descending' 'sort name:desc '
click_at "$name_head"
expect_re 'back to unsorted' 'sort name: sel'
row=$(label_parent 'person 0')
click_in $((table + 2)) "$row"
expect_re 'the row click selected person 0' 'sel [0-9]+ tree'

step 'Tree: click selects, ArrowRight expands'
src_row=$(label_parent 'src')
click_in $((tree + 1)) "$src_row"
expect 'selected src' 'tree src keys'
xdotool key Right
expect 'the folder expanded' 'kind=label text="a.mbt"'

step 'focusable row: focusStyle, Mod+K and ArrowDown shortcuts'
click_at "$focus_row"
expect_re 'the focus look arrived' "set-visual id=$focus_row .*bg=#ffe9a8"
xdotool key ctrl+k
expect 'Mod+K shortcut' 'keys mod-k '
xdotool key Down
expect 'ArrowDown shortcut' 'keys down '

step 'Modal: opens over the page and Escape closes it'
click_at "$modal_btn"
expect 'modal state' 'modal open'
expect 'modal content mounted' 'kind=label text="Hello from the modal"'
xdotool key Escape
expect 'modal closed' 'modal closed'
expect_re 'modal content removed' 'patch remove id=1[0-9]{9}'

step 'nothing was re-created: no whole-tree commit'
[ "$(count 'parent=0 index=0 kind=column')" = 1 ] || fail 'the root column was created more than once'
echo 'ok: the static skeleton was never re-created'

step 'close'
python3 tests/x11-close.py "$win"
wait "$pid"
trap - EXIT HUP INT TERM
rm -f "$log"
echo 'GTK Wave 2A v0.6.0 end-to-end passed'
