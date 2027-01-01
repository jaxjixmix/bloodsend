#!/bin/bash
# Package the built bloodsend binary as a Linux tarball.
# Usage: scripts/package-linux.sh <version> <binary> <out-dir>
set -euo pipefail
VERSION="${1:?version}"
BIN="${2:?binary}"
OUT_DIR="${3:-dist}"
MACH="$(uname -m)"
case "$MACH" in
  x86_64|amd64) ARCH=x86_64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) ARCH="$MACH" ;;
esac
[ -x "$BIN" ] || { echo "binary not found: $BIN" >&2; exit 1; }
mkdir -p "$OUT_DIR"
ROOT="$(mktemp -d)"
STAGE="$ROOT/BloodSend-$VERSION-linux-$ARCH"
mkdir -p "$STAGE"
cp "$BIN" "$STAGE/bloodsend"
chmod +x "$STAGE/bloodsend"
cp -R examples "$STAGE/examples"
cat > "$STAGE/INSTALL.txt" <<TXT
BloodSend $VERSION — a Bruno-compatible API client written in Blood (Linux $ARCH)

Install:
  sudo install -m 755 bloodsend /usr/local/bin/bloodsend

CLI:
  bloodsend --help
  bloodsend list examples/bruno-demo
  bloodsend send examples/bruno-demo repo --env Public
  bloodsend run examples/bruno-demo --env Public --reporter-json report.json
  bloodsend history list

MCP server:
  bloodsend mcp --collection examples/bruno-demo

Native GUI:
  bloodsend ui examples/bruno-demo --env Public
  (Linux GUI needs wgpu-native v29, a Vulkan driver, and Wayland/X11/FreeType/
   HarfBuzz/Fontconfig dev libs; without the renderer it runs headless only.
   See https://github.com/jaxjixmix/bloodsend#readme)

Keychain secrets: supported on macOS and Windows; Linux returns Unsupported.
TXT
TARBALL="$OUT_DIR/BloodSend-$VERSION-linux-$ARCH.tar.gz"
tar -czf "$TARBALL" -C "$ROOT" "BloodSend-$VERSION-linux-$ARCH"
echo "created $TARBALL"
if command -v sha256sum >/dev/null 2>&1; then sha256sum "$TARBALL"; else shasum -a 256 "$TARBALL"; fi
