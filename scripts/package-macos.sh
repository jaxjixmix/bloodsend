#!/bin/bash
# Package the built bloodsend binary as a macOS DMG.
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
cp "$BIN" "$STAGE/bloodsend"
codesign --force --sign - "$STAGE/bloodsend" >/dev/null 2>&1 || true
cp -R examples "$STAGE/examples"
cat > "$STAGE/README.txt" <<TXT
BloodSend $VERSION — a Bruno-compatible API client written in Blood (macOS $ARCH)

WHAT'S INSIDE
  bloodsend        one native binary: CLI + GUI + MCP server
  examples/        Bruno-format demo collection (bruno-demo) + demo.http
  Install BloodSend.command   copies bloodsend to /usr/local/bin

GUI (native, two themes — Bloody default + Neutral)
  bloodsend ui examples/bruno-demo --env Public
  bloodsend ui examples/bruno-demo --env Public --theme neutral

CLI
  bloodsend --help
  bloodsend list examples/bruno-demo
  bloodsend send examples/bruno-demo repo --env Public
  bloodsend run examples/bruno-demo --env Public --reporter-json report.json
  bloodsend history list
  bloodsend import curl "curl https://httpbin.org/get" --out my-collection
  bloodsend export curl examples/bruno-demo --env Public

MCP SERVER (for agents)
  bloodsend mcp --collection examples/bruno-demo

Docs: https://github.com/jaxjixmix/bloodsend
TXT
cat > "$STAGE/Install BloodSend.command" <<'CMD'
#!/bin/bash
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="/usr/local/bin"
if [ ! -w "$DEST" ]; then
  echo "Installing bloodsend to $DEST (sudo may prompt for your password)"
  sudo mkdir -p "$DEST"
  sudo cp "$DIR/bloodsend" "$DEST/bloodsend"
  sudo chmod +x "$DEST/bloodsend"
else
  mkdir -p "$DEST"
  cp "$DIR/bloodsend" "$DEST/bloodsend"
  chmod +x "$DEST/bloodsend"
fi
echo "Installed: $DEST/bloodsend"
"$DEST/bloodsend" version
echo "Try: bloodsend --help"
CMD
chmod +x "$STAGE/Install BloodSend.command"
DMG="$OUT_DIR/BloodSend-$VERSION-$ARCH.dmg"
hdiutil create -volname "BloodSend $VERSION" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null
echo "created $DMG"
shasum -a 256 "$DMG"
