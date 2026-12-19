#!/bin/sh
set -eu
for backend in windows macos; do
  for exe in "_build/native/debug/build/cmd/counter_${backend}/counter_${backend}.exe" \
             "_build/native/debug/build/cmd/async_io_${backend}/async_io_${backend}.exe" \
             "_build/native/debug/build/cmd/tsx_todo_${backend}/tsx_todo_${backend}.exe" \
             "_build/native/debug/build/cmd/widgets_${backend}/widgets_${backend}.exe" \
             "_build/native/debug/build/cmd/repo_explorer_${backend}/repo_explorer_${backend}.exe" \
             "_build/native/debug/build/cmd/stream_workbench_${backend}/stream_workbench_${backend}.exe" \
             "_build/native/debug/build/cmd/ai_chat_${backend}/ai_chat_${backend}.exe"; do
    if "$exe" > /dev/null 2>&1; then
      echo "$exe unexpectedly opened on this platform" >&2
      exit 1
    fi
  done
done
echo 'unsupported platform backends fail cleanly'
