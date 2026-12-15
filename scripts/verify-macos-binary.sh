#!/bin/sh
# Verify a macOS Mach-O binary's deployment target and dynamic libraries.
#
# Usage: sh scripts/verify-macos-binary.sh <binary> [min_version]   (default 13.0)
#
# Fails unless LC_BUILD_VERSION minos equals <min_version> (it must match the
# Info.plist LSMinimumSystemVersion) and every LC_LOAD_DYLIB is a system library
# (/usr/lib/... or /System/Library/...), i.e. nothing from Homebrew or /usr/local.
set -eu

BIN=${1:?usage: verify-macos-binary.sh <binary> [min_version]}
MIN=${2:-13.0}

if [ ! -f "$BIN" ]; then
  echo "error: binary not found: $BIN" >&2
  exit 1
fi

if command -v vtool >/dev/null 2>&1; then
  vtool -arch arm64 -show-build "$BIN" || vtool -show-build "$BIN" || true
fi

INFO=$(otool -arch arm64 -l "$BIN" 2>/dev/null || otool -l "$BIN")
BUILD=$(printf '%s\n' "$INFO" | awk '
  /^Load command/ { inb = 0 }
  /cmd LC_BUILD_VERSION/ { inb = 1; n++ }
  inb && $1 == "platform" { platform = $2 }
  inb && $1 == "minos" { minos = $2 }
  inb && $1 == "sdk" { sdk = $2 }
  END { if (n == 1) print platform, minos, sdk }')
if [ -z "$BUILD" ]; then
  echo "error: $BIN: expected exactly one LC_BUILD_VERSION load command" >&2
  exit 1
fi
set -- $BUILD
PLATFORM=$1
MINOS=$2
SDK=$3
echo "$BIN: LC_BUILD_VERSION platform=$PLATFORM minos=$MINOS sdk=$SDK"
if [ "$PLATFORM" != "1" ]; then
  echo "error: $BIN: platform is $PLATFORM, expected 1 (macOS)" >&2
  exit 1
fi
case "$MINOS" in
  "$MIN"|"$MIN.0") ;;
  *)
    echo "error: $BIN: minos is $MINOS, expected $MIN (must match LSMinimumSystemVersion)" >&2
    exit 1 ;;
esac

LIBS=$(otool -arch arm64 -L "$BIN" 2>/dev/null || otool -L "$BIN")
BAD=$(printf '%s\n' "$LIBS" | tail -n +2 | awk '{ print $1 }' | grep -v -e '^/usr/lib/' -e '^/System/Library/' || true)
if [ -n "$BAD" ]; then
  echo "error: $BIN links non-system libraries:" >&2
  printf '%s\n' "$BAD" >&2
  exit 1
fi
printf '%s\n' "$LIBS" | tail -n +2 | awk '{ print "  dylib: " $1 }'
echo "ok: $BIN targets macOS $MIN and links only system libraries"
