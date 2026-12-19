#!/bin/sh
# Runs tests/macos_hardening (the AppKit backend driven through the shim ABI with
# the calls that used to raise an uncaught Objective-C exception): SetEnabled on an
# image and a progress bar, SetSelected / SetSelection out of range, native
# measurement of select / progress / slider, and a component tree deeper than 24
# levels; then the box of a padded <Text> pill (12pt padding, green background):
# the NSTextField is inset by the padding from the decoration view, the window
# rendered into a bitmap has only the background in the top/left/bottom padding
# bands and text ink inside the padding, an <Input> with only a background keeps
# its native bezel, one with a border drops it and centres its text, and the
# decoration view comes and goes with the style; then protocol v8: interactive cards, labels
# and images (real NSEvents through NSWindow: click, double click, release away, hover),
# <Input> placeholder / password / Return, a file drop and the OpenExternal safety rules; then protocol v9:
# the NSStatusItem (title, tooltip, icon, menu choice -> MenuSelected, click -> TrayActivated, update, remove) and
# Notify from an unbundled binary (recorded, never delivered, never raises); then protocol v10: focusable
# containers and labels (the Focus patch, a real click, Blur), the navigation keys, window limits / position /
# centre / always-on-top / focus and one-shot timers.
# The tool exits non-zero (or dies on an NSException) on failure.
set -eu
exe=${1:?Pass absolute path to macos_hardening.exe}
out=$(mktemp "${TMPDIR:-/tmp}/luna-hardening.XXXXXX")
trap 'rm -f "$out"' EXIT HUP INT TERM
status=0
perl -e 'alarm 90; exec @ARGV' "$exe" >"$out" 2>&1 || status=$?
cat "$out"
[ "$status" -eq 0 ] || { echo "FAILED: macos_hardening exited with status $status" >&2; exit 1; }
for line in \
  'luna-hardening: set-enabled on image/progress ok' \
  'luna-hardening: out-of-range set-selected ok' \
  'luna-hardening: out-of-range set-selection ok' \
  'luna-hardening: native measurement of select/progress/slider ok' \
  'luna-hardening: deep tree create/remove ok' \
  'luna-hardening: padded text pill is inset and painted ok' \
  'luna-hardening: input bezel and border ok' \
  'luna-hardening: decoration lifecycle ok' \
  'luna-hardening: interactive containers, labels and hit testing ok' \
  'luna-hardening: input placeholder, password and Submitted ok' \
  'luna-hardening: file drop ok' \
  'luna-hardening: OpenExternal safety ok' \
  'luna-hardening: tray and notifications ok' \
  'luna-hardening: focus and navigation keys ok' \
  'luna-hardening: window commands ok' \
  'luna-hardening: timers ok' \
  'luna-hardening: passed'; do
  grep -qF "$line" "$out" || { echo "FAILED: missing '$line'" >&2; exit 1; }
done
echo 'macOS backend hardening passed'
