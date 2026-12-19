#!/bin/sh
# Enforce the package layering of docs/architecture.md by reading moon.pkg
# imports (the equivalent of NSGo's layering test):
#   taffy     imports no Luna package
#   core      imports taffy only
#   examples  import core only (so does tests/tsx_fixtures, compiled TSX); the
#             ones with real I/O (examples/repo_explorer) may also import the
#             portable net package, never a platform backend
#   desktop/common imports core only
#   desktop/<os> import core and desktop/common (never another backend)
#   tsx       imports no Luna package (the compiler is pure MoonBit stdlib)
#   net       imports no Luna package (portable HTTP types, redirect policy, mock:
#             never core, desktop/* or another net/* package)
#   net/native, net/testkit import net only; net/<os> import net, net/native
#             (and net/testkit for their tests), never another platform
#   tests/net_fetch_<os> import their net/<os> and net/testkit
#   cmd/*     import examples and exactly one desktop backend (and, for apps
#             with HTTP, core and the matching net/<os> backend), except
#   cmd/luna-tsx, the compiler CLI, and cmd/luna, the developer CLI (new / dev /
#   check / bundle): they import tsx only and no backend
set -eu
fail=0
check() { # check <pkgfile> <allowed-regex>
  for dep in $(grep -o '"luna-native/luna/[^"]*"' "$1" | tr -d '"' | sed 's#luna-native/luna/##' || true); do
    if ! echo "$dep" | grep -Eq "$2"; then
      echo "layering violation: $1 imports $dep" >&2
      fail=1
    fi
  done
}
[ -f taffy/moon.pkg ] && check taffy/moon.pkg '^$'
[ -f core/moon.pkg ] && check core/moon.pkg '^taffy$'
[ -f tsx/moon.pkg ] && check tsx/moon.pkg '^$'
[ -f net/moon.pkg ] && check net/moon.pkg '^$'
for f in net/native/moon.pkg net/testkit/moon.pkg; do [ -f "$f" ] && check "$f" '^net$'; done
for f in net/linux/moon.pkg net/macos/moon.pkg net/windows/moon.pkg; do
  [ -f "$f" ] && check "$f" '^net(/native|/testkit)?$'
done
for f in tests/net_fetch_*/moon.pkg; do [ -f "$f" ] && check "$f" '^net/(linux|macos|windows|testkit)$'; done
for f in examples/*/moon.pkg tests/tsx_fixtures/moon.pkg; do check "$f" '^(core|net)$'; done
for f in desktop/*/moon.pkg; do
  case "$f" in desktop/common/*) check "$f" "^core$" ;; *) check "$f" "^(core|desktop/common)$" ;; esac
done
for f in cmd/*/moon.pkg; do
  case "$f" in
    cmd/luna-tsx/*|cmd/luna/*) check "$f" '^tsx$'; continue ;;
  esac
  check "$f" '^(core|examples/[a-z_]+|desktop/[a-z]+|net/(linux|macos|windows))$'
  n=$(grep -c '"luna-native/luna/desktop/' "$f" || true)
  if [ "$n" -ne 1 ]; then echo "layering violation: $f must import exactly one backend (has $n)" >&2; fail=1; fi
done
[ "$fail" -eq 0 ] && echo 'package layering ok'
exit "$fail"
