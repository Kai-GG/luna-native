#!/bin/sh
set -eu
for backend in windows macos; do
  exe="_build/native/debug/build/cmd/counter_${backend}/counter_${backend}.exe"
  if "$exe" > /dev/null; then
    echo "$backend unexpectedly opened on this platform" >&2
    exit 1
  fi
done
echo 'unsupported platform backends fail cleanly'
