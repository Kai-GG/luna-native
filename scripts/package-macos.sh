#!/bin/sh
# Build a release native arm64 Luna macOS demo (any `cmd/<pkg>` AppKit target)
# and package it as a self-contained, ad-hoc signed macOS application bundle.
# By default that is "Luna Native.app" (cmd/counter_macos). LICENSE, NOTICE and
# taffy/LICENSE-MIT are copied into Contents/Resources.
#
# Usage:
#   sh scripts/package-macos.sh [output_dir]
#
#   # The TSX todo demo:
#   LUNA_TARGET=cmd/tsx_todo_macos LUNA_APP_NAME="Luna TSX Todo" \
#   LUNA_EXEC_NAME=luna-tsx-todo LUNA_BUNDLE_ID=io.github.kai-gg.luna-tsx-todo \
#     sh scripts/package-macos.sh dist
#
#   # Luna AI Chat (the v0.6.0 flagship):
#   LUNA_TARGET=cmd/ai_chat_macos LUNA_APP_NAME="Luna AI Chat" \
#   LUNA_EXEC_NAME=luna-ai-chat LUNA_BUNDLE_ID=io.github.kai-gg.luna-ai-chat \
#     sh scripts/package-macos.sh dist
#
#   # Stream & Log Workbench (the v0.5.0 flagship):
#   LUNA_TARGET=cmd/stream_workbench_macos LUNA_APP_NAME="Luna Stream Workbench" \
#   LUNA_EXEC_NAME=luna-stream-workbench LUNA_BUNDLE_ID=io.github.kai-gg.luna-stream-workbench \
#     sh scripts/package-macos.sh dist
#
#   # GitHub Repo Explorer:
#   LUNA_TARGET=cmd/repo_explorer_macos LUNA_APP_NAME="Luna Repo Explorer" \
#   LUNA_EXEC_NAME=luna-repo-explorer LUNA_BUNDLE_ID=io.github.kai-gg.luna-repo-explorer \
#     sh scripts/package-macos.sh dist
#
# Optional environment variables:
#   LUNA_TARGET         moon package to build, relative to the project directory
#                       (default: cmd/counter_macos)
#   LUNA_PROJECT_DIR    The moon project to build (default: this repo). `luna bundle`
#                       sets it to an application project that depends on Luna Native;
#                       LICENSE, NOTICE and taffy/LICENSE-MIT still come from this repo.
#   LUNA_APP_NAME       Bundle / display name, also "<name>.app" (default: "Luna Native")
#   LUNA_EXEC_NAME      CFBundleExecutable (default: luna-native)
#   LUNA_BUNDLE_ID      CFBundleIdentifier (default: io.github.kai-gg.luna-native)
#   LUNA_APP_VERSION    CFBundleShortVersionString / CFBundleVersion (default: moon.mod version)
#   LUNA_SIGN_IDENTITY  codesign identity (default: "-", ad-hoc)
#   LUNA_MACOS_MIN_VERSION
#                       Minimum macOS version: used as MACOSX_DEPLOYMENT_TARGET
#                       (Mach-O LC_BUILD_VERSION minos) and Info.plist
#                       LSMinimumSystemVersion (default: 13.0)
set -eu

if [ "$(uname -s)" != "Darwin" ]; then
  echo "error: scripts/package-macos.sh must run on macOS" >&2
  exit 1
fi
if [ "$(uname -m)" != "arm64" ]; then
  echo "error: macOS x86-64 is not supported; arm64 (Apple Silicon) is required" >&2
  exit 1
fi

for tool in moon swiftc iconutil plutil codesign lipo; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "error: required tool not found in PATH: $tool" >&2
    exit 1
  fi
done

ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT_DIR=${1:-$ROOT/dist}
mkdir -p "$OUT_DIR"
OUT_DIR=$(cd "$OUT_DIR" && pwd)

PROJECT=${LUNA_PROJECT_DIR:-$ROOT}
TARGET=${LUNA_TARGET:-cmd/counter_macos}
APP_NAME=${LUNA_APP_NAME:-Luna Native}
EXEC_NAME=${LUNA_EXEC_NAME:-luna-native}
BUNDLE_ID=${LUNA_BUNDLE_ID:-io.github.kai-gg.luna-native}
SIGN_ID=${LUNA_SIGN_IDENTITY:--}
DEFAULT_VERSION=$(sed -n 's/^version = "\([^"]*\)"/\1/p' "$PROJECT/moon.mod" | head -n 1)
APP_VERSION=${LUNA_APP_VERSION:-${DEFAULT_VERSION:-0.0.0}}
MACOS_MIN_VERSION=${LUNA_MACOS_MIN_VERSION:-13.0}
case "$MACOS_MIN_VERSION" in
  ''|*[!0-9.]*|.*|*.)
    echo "error: LUNA_MACOS_MIN_VERSION must look like 13.0 (got '$MACOS_MIN_VERSION')" >&2
    exit 1 ;;
esac
# Without this, clang targets the runner's own SDK (macos-latest is macOS 26), and the
# binary gets minos 26.0 and refuses to launch on older macOS despite Info.plist.
export MACOSX_DEPLOYMENT_TARGET="$MACOS_MIN_VERSION"

TARGET=${TARGET#./}
TARGET=${TARGET%/}
if [ ! -f "$PROJECT/$TARGET/moon.pkg" ]; then
  echo "error: LUNA_TARGET '$TARGET' is not a moon package under $PROJECT" >&2
  exit 1
fi
case "$APP_NAME$EXEC_NAME$BUNDLE_ID" in
  */*|*\<*|*\>*|*\&*|*\"*)
    echo "error: LUNA_APP_NAME / LUNA_EXEC_NAME / LUNA_BUNDLE_ID must not contain / < > & or quotes" >&2
    exit 1 ;;
esac

APP_DIR="$OUT_DIR/$APP_NAME.app"
TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/luna-pkg.XXXXXX")
cleanup() {
  rm -rf "$TMP_DIR"
}
trap cleanup EXIT HUP INT TERM

echo "== Building release native arm64 binary ($TARGET, macOS >= $MACOS_MIN_VERSION)"
BUILD_LOG="$TMP_DIR/moon-build.log"
if ! (cd "$PROJECT" && moon build "$TARGET" --target native --release) >"$BUILD_LOG" 2>&1; then
  cat "$BUILD_LOG" >&2
  exit 1
fi
cat "$BUILD_LOG"
if grep -E "was built for newer|built for newer 'macOS'|newer macOS version" "$BUILD_LOG" >&2; then
  echo "error: linker reported an object built for a newer macOS than $MACOS_MIN_VERSION" >&2
  exit 1
fi
BIN="$PROJECT/_build/native/release/build/$TARGET/$(basename "$TARGET").exe"
if [ ! -f "$BIN" ]; then
  # inside a moon.work workspace the module name is part of the path
  MOD_NAME=$(sed -n 's/^name = "\([^"]*\)"/\1/p' "$PROJECT/moon.mod" | head -n 1)
  BIN="$PROJECT/_build/native/release/build/$MOD_NAME/$TARGET/$(basename "$TARGET").exe"
fi
if [ ! -f "$BIN" ]; then
  echo "error: expected release binary not found at $BIN" >&2
  exit 1
fi

ARCHS=$(lipo -archs "$BIN")
if [ "$ARCHS" != "arm64" ]; then
  echo "error: expected arm64 binary, got: $ARCHS" >&2
  exit 1
fi

sh "$ROOT/scripts/verify-macos-binary.sh" "$BIN" "$MACOS_MIN_VERSION" --libsystem-only

echo "== Assembling $APP_DIR"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$BIN" "$APP_DIR/Contents/MacOS/$EXEC_NAME"
chmod 0755 "$APP_DIR/Contents/MacOS/$EXEC_NAME"
printf 'APPL????' > "$APP_DIR/Contents/PkgInfo"

# Apache-2.0 section 4(d): LICENSE and NOTICE travel inside the bundle, and the MIT
# notice of the ported Taffy code stays at the path NOTICE names (taffy/LICENSE-MIT).
for f in LICENSE NOTICE taffy/LICENSE-MIT; do
  if [ ! -s "$ROOT/$f" ]; then
    echo "error: $ROOT/$f is missing or empty" >&2
    exit 1
  fi
done
cp "$ROOT/LICENSE" "$ROOT/NOTICE" "$APP_DIR/Contents/Resources/"
mkdir -p "$APP_DIR/Contents/Resources/taffy"
cp "$ROOT/taffy/LICENSE-MIT" "$APP_DIR/Contents/Resources/taffy/LICENSE-MIT"

cat > "$APP_DIR/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key>
  <string>en</string>
  <key>CFBundleDisplayName</key>
  <string>$APP_NAME</string>
  <key>CFBundleExecutable</key>
  <string>$EXEC_NAME</string>
  <key>CFBundleIconFile</key>
  <string>AppIcon</string>
  <key>CFBundleIdentifier</key>
  <string>$BUNDLE_ID</string>
  <key>CFBundleInfoDictionaryVersion</key>
  <string>6.0</string>
  <key>CFBundleName</key>
  <string>$APP_NAME</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>$APP_VERSION</string>
  <key>CFBundleVersion</key>
  <string>$APP_VERSION</string>
  <key>LSApplicationCategoryType</key>
  <string>public.app-category.developer-tools</string>
  <key>LSMinimumSystemVersion</key>
  <string>$MACOS_MIN_VERSION</string>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSSupportsAutomaticGraphicsSwitching</key>
  <true/>
</dict>
</plist>
EOF
plutil -lint "$APP_DIR/Contents/Info.plist" >/dev/null

echo "== Generating AppIcon.icns"
cat > "$TMP_DIR/gen_icon.swift" <<'SWIFT'
import CoreGraphics
import Foundation
import ImageIO

func renderIcon(size: Int, to url: URL) -> Bool {
  let s = CGFloat(size)
  let colorSpace = CGColorSpaceCreateDeviceRGB()
  let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
  guard let ctx = CGContext(
    data: nil,
    width: size,
    height: size,
    bitsPerComponent: 8,
    bytesPerRow: size * 4,
    space: colorSpace,
    bitmapInfo: bitmapInfo
  ) else {
    return false
  }

  ctx.setAllowsAntialiasing(true)
  ctx.setShouldAntialias(true)

  // macOS-style rounded icon tile with Apple HIG ~10% inset
  let inset = s * 0.098
  let rect = CGRect(x: inset, y: inset, width: s - 2 * inset, height: s - 2 * inset)
  let radius = rect.width * 0.225
  let bgPath = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)

  ctx.saveGState()
  ctx.addPath(bgPath)
  ctx.clip()
  let bgColors = [
    CGColor(red: 0.169, green: 0.208, blue: 0.376, alpha: 1.0),
    CGColor(red: 0.094, green: 0.118, blue: 0.231, alpha: 1.0),
  ] as CFArray
  let locations: [CGFloat] = [0.0, 1.0]
  if let grad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: locations) {
    ctx.drawLinearGradient(
      grad,
      start: CGPoint(x: s * 0.5, y: rect.maxY),
      end: CGPoint(x: s * 0.5, y: rect.minY),
      options: []
    )
  }
  ctx.restoreGState()

  ctx.saveGState()
  ctx.addPath(bgPath)
  ctx.setStrokeColor(CGColor(red: 1.0, green: 1.0, blue: 1.0, alpha: 0.14))
  ctx.setLineWidth(max(1.0, s * 0.012))
  ctx.strokePath()
  ctx.restoreGState()

  // Warm moon gold crescent matching Luna Native's crescent icon
  ctx.beginTransparencyLayer(auxiliaryInfo: nil)
  let cx = s * 0.49
  let cy = s * 0.50
  let r = s * 0.275
  let moonRect = CGRect(x: cx - r, y: cy - r, width: 2 * r, height: 2 * r)
  ctx.saveGState()
  ctx.addEllipse(in: moonRect)
  ctx.clip()
  let moonColors = [
    CGColor(red: 0.992, green: 0.855, blue: 0.435, alpha: 1.0),
    CGColor(red: 0.925, green: 0.710, blue: 0.200, alpha: 1.0),
  ] as CFArray
  if let mGrad = CGGradient(colorsSpace: colorSpace, colors: moonColors, locations: locations) {
    ctx.drawLinearGradient(
      mGrad,
      start: CGPoint(x: cx - r * 0.3, y: cy + r),
      end: CGPoint(x: cx + r * 0.3, y: cy - r),
      options: []
    )
  }
  ctx.restoreGState()

  let cutR = r * 0.80
  let cutCx = cx + r * 0.42
  let cutCy = cy + r * 0.14
  let cutRect = CGRect(x: cutCx - cutR, y: cutCy - cutR, width: 2 * cutR, height: 2 * cutR)
  ctx.setBlendMode(.clear)
  ctx.fillEllipse(in: cutRect)
  ctx.setBlendMode(.normal)
  ctx.endTransparencyLayer()

  guard let image = ctx.makeImage(),
        let dest = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)
  else {
    return false
  }
  CGImageDestinationAddImage(dest, image, nil)
  return CGImageDestinationFinalize(dest)
}

guard CommandLine.arguments.count >= 2 else {
  fputs("usage: gen_icon <iconset_dir>\n", stderr)
  exit(1)
}

let outDir = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
do {
  try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
} catch {
  fputs("error: failed to create iconset directory: \(error)\n", stderr)
  exit(1)
}

let specs: [(String, Int)] = [
  ("icon_16x16.png", 16),
  ("icon_16x16@2x.png", 32),
  ("icon_32x32.png", 32),
  ("icon_32x32@2x.png", 64),
  ("icon_128x128.png", 128),
  ("icon_128x128@2x.png", 256),
  ("icon_256x256.png", 256),
  ("icon_256x256@2x.png", 512),
  ("icon_512x512.png", 512),
  ("icon_512x512@2x.png", 1024),
]

for (name, px) in specs {
  let url = outDir.appendingPathComponent(name)
  if !renderIcon(size: px, to: url) {
    fputs("error: failed to render \(name)\n", stderr)
    exit(1)
  }
}
SWIFT

swiftc -O "$TMP_DIR/gen_icon.swift" -o "$TMP_DIR/gen_icon"
"$TMP_DIR/gen_icon" "$TMP_DIR/AppIcon.iconset"
iconutil -c icns "$TMP_DIR/AppIcon.iconset" -o "$APP_DIR/Contents/Resources/AppIcon.icns"
if [ ! -s "$APP_DIR/Contents/Resources/AppIcon.icns" ]; then
  echo "error: failed to create AppIcon.icns" >&2
  exit 1
fi

echo "== Code signing ($SIGN_ID)"
xattr -cr "$APP_DIR" 2>/dev/null || true
codesign --force --deep --sign "$SIGN_ID" "$APP_DIR"
codesign --verify --deep --strict "$APP_DIR"

echo "Packaged: $APP_DIR"
echo "  version: $APP_VERSION ($BUNDLE_ID)"
echo "  arch:    $ARCHS"
echo "  size:    $(du -sh "$APP_DIR" | awk '{print $1}')"
