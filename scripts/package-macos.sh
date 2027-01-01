#!/bin/bash
# Package the built bloodsend binary as a macOS DMG containing a drag-to-Applications
# BloodSend.app bundle plus a CLI installer.
# Usage: scripts/package-macos.sh <version> <binary> <out-dir>
set -euo pipefail
VERSION="${1:?version}"
BIN="${2:?binary}"
OUT_DIR="${3:-dist}"
ARCH="$(uname -m)"
[ -x "$BIN" ] || { echo "binary not found: $BIN" >&2; exit 1; }
mkdir -p "$OUT_DIR"
STAGE="$(mktemp -d)/BloodSend"
mkdir -p "$STAGE"

# --- BloodSend.app ---------------------------------------------------------
APP="$STAGE/BloodSend.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/examples"
cp "$BIN" "$APP/Contents/Resources/bloodsend"
chmod +x "$APP/Contents/Resources/bloodsend"
cp -R examples/bruno-demo "$APP/Contents/Resources/examples/bruno-demo"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleDisplayName</key><string>BloodSend</string>
  <key>CFBundleExecutable</key><string>BloodSend</string>
  <key>CFBundleIdentifier</key><string>dev.bloodsend.app</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>BloodSend</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>LSApplicationCategoryType</key><string>public.app-category.developer-tools</string>
</dict>
</plist>
PLIST
cat > "$APP/Contents/MacOS/BloodSend" <<'LAUNCH'
#!/bin/bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
RES="$(cd "$HERE/../Resources" && pwd)"
BIN="$RES/bloodsend"
COL="${BLOODSEND_COLLECTION:-}"
if [ -z "$COL" ] || [ ! -e "$COL" ]; then
  if [ $# -ge 1 ] && [ -e "$1" ]; then
    COL="$1"
  else
    DEST="$HOME/Library/Application Support/BloodSend"
    COL="$DEST/collection"
    if [ ! -d "$COL" ]; then
      mkdir -p "$DEST"
      cp -R "$RES/examples/bruno-demo" "$COL"
    fi
  fi
fi
if [ -f "$COL/environments/Public.bru" ]; then
  exec "$BIN" ui "$COL" --env Public
else
  exec "$BIN" ui "$COL"
fi
LAUNCH
chmod +x "$APP/Contents/MacOS/BloodSend"
codesign --force --sign - "$APP/Contents/Resources/bloodsend" >/dev/null 2>&1 || true
codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true

# --- Applications symlink + CLI installer + README -------------------------
ln -s /Applications "$STAGE/Applications"
cp -R examples "$STAGE/examples"
cat > "$STAGE/Install BloodSend CLI.command" <<'CMD'
#!/bin/bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="/usr/local/bin"
if [ ! -w "$DEST" ]; then
  echo "Installing bloodsend CLI to $DEST (sudo may prompt for your password)"
  sudo mkdir -p "$DEST"
  sudo cp "$DIR/BloodSend.app/Contents/Resources/bloodsend" "$DEST/bloodsend"
  sudo chmod +x "$DEST/bloodsend"
else
  mkdir -p "$DEST"
  cp "$DIR/BloodSend.app/Contents/Resources/bloodsend" "$DEST/bloodsend"
  chmod +x "$DEST/bloodsend"
fi
echo "Installed: $DEST/bloodsend"
"$DEST/bloodsend" version
echo "Try: bloodsend --help"
CMD
chmod +x "$STAGE/Install BloodSend CLI.command"
cat > "$STAGE/README.txt" <<TXT
BloodSend $VERSION — a Bruno-compatible API client written in Blood (macOS $ARCH)

INSTALL
  1. Drag BloodSend.app to the Applications folder (symlink in this DMG).
  2. First launch: right-click BloodSend.app -> Open (ad-hoc signed, not notarized).
     It opens the bundled bruno-demo collection in Library/Application Support/BloodSend.
  3. Optional CLI: double-click "Install BloodSend CLI.command" to copy bloodsend
     to /usr/local/bin (CLI + MCP server share the same binary as the app).

CUSTOM COLLECTIONS
  CLI:   bloodsend ui /path/to/collection --env Name
  App:   BLOODSEND_COLLECTION=/path/to/collection open -a BloodSend

OTHER COMMANDS (after CLI install)
  bloodsend --help
  bloodsend list examples/bruno-demo
  bloodsend send examples/bruno-demo repo --env Public
  bloodsend run examples/bruno-demo --env Public --reporter-json report.json
  bloodsend history list
  bloodsend import curl "curl https://httpbin.org/get" --out my-collection
  bloodsend export curl examples/bruno-demo --env Public
  bloodsend mcp --collection examples/bruno-demo

The app bundles two themes: Bloody (default) and Neutral (switch in the header).
Docs: https://github.com/jaxjixmix/bloodsend
TXT

DMG="$OUT_DIR/BloodSend-$VERSION-$ARCH.dmg"
rm -f "$DMG"
hdiutil create -volname "BloodSend $VERSION" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null
echo "created $DMG"
shasum -a 256 "$DMG"
