#!/bin/sh
# The TSX packages (compiler, CLI, example, compiled fixtures) must be free of
# compiler warnings on both targets. `moon check -d` would also deny warnings
# that newer toolchains raise in unrelated manifests (for example desktop/gtk),
# so run a plain check and fail only on diagnostics located in these packages.
#   sh tests/tsx-warnings.sh
set -eu
fail=0
check() { # check <target> <packages...>
  target="$1"; shift
  out="$(moon check "$@" --target "$target" 2>&1)" || { echo "$out" >&2; echo "moon check failed ($target)" >&2; fail=1; return; }
  if echo "$out" | grep -E '╭─\[ .*/(tsx|cmd/luna-tsx|cmd/luna|cmd/tsx_todo[a-z_]*|cmd/widgets[a-z_]*|cmd/repo_explorer[a-z_]*|cmd/stream_workbench[a-z_]*|cmd/ai_chat[a-z_]*|examples/tsx_todo|examples/widgets|examples/repo_explorer|examples/stream_workbench|examples/ai_chat|tests/tsx_fixtures|tests/gtk_wave2)/[^ ]+:[0-9]+:[0-9]+ \]' >/dev/null; then
    echo "$out" >&2
    echo "warnings in the TSX packages ($target)" >&2
    fail=1
  fi
}
check native tsx cmd/luna-tsx cmd/luna examples/tsx_todo examples/widgets examples/repo_explorer cmd/repo_explorer examples/stream_workbench cmd/stream_workbench examples/ai_chat cmd/ai_chat tests/tsx_fixtures tests/gtk_wave2
check js tsx examples/tsx_todo examples/widgets examples/repo_explorer examples/stream_workbench examples/ai_chat tests/tsx_fixtures
[ "$fail" -eq 0 ] && echo 'TSX packages are warning-free'
exit "$fail"
