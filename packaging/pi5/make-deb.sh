#!/bin/bash
# Build revc-pi5 arm64 .deb from a completed native Pi build.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
VERSION="1.0-1"
PKG_NAME="revc-pi5"
STAGE="$ROOT/packaging/pi5/stage"
DEB="$ROOT/${PKG_NAME}_${VERSION}_arm64.deb"
BINARY="$ROOT/bin/linux-arm64-librw_gl3_glfw-oal/Release/reVC"

if [ ! -f "$BINARY" ]; then
	echo "ERROR: Build the binary first: ./packaging/pi5/build-native.sh"
	exit 1
fi

rm -rf "$STAGE"
mkdir -p "$STAGE/DEBIAN"
mkdir -p "$STAGE/usr/bin"
mkdir -p "$STAGE/usr/lib/revc-pi5/gamefiles"
mkdir -p "$STAGE/usr/share/applications"
mkdir -p "$STAGE/usr/share/pixmaps"

cp "$ROOT/packaging/debian/control" "$STAGE/DEBIAN/control"
cp "$ROOT/packaging/pi5/revc-pi5-launcher" "$STAGE/usr/bin/revc-pi5"
chmod 755 "$STAGE/usr/bin/revc-pi5"
cp "$BINARY" "$STAGE/usr/lib/revc-pi5/reVC"
chmod 755 "$STAGE/usr/lib/revc-pi5/reVC"
cp -a "$ROOT/gamefiles/." "$STAGE/usr/lib/revc-pi5/gamefiles/"
cp "$ROOT/packaging/debian/revc-pi5.desktop" "$STAGE/usr/share/applications/revc-pi5.desktop"

ICON="$ROOT/packaging/pi5/revc-pi5.png"
if [ ! -f "$ICON" ]; then
	if command -v convert >/dev/null 2>&1 && [ -f "$ROOT/res/images/logo.svg" ]; then
		convert -background none "$ROOT/res/images/logo.svg" -resize 128x128 "$ICON"
	elif command -v rsvg-convert >/dev/null 2>&1 && [ -f "$ROOT/res/images/logo.svg" ]; then
		rsvg-convert -w 128 -h 128 "$ROOT/res/images/logo.svg" -o "$ICON"
	fi
fi
if [ -f "$ICON" ]; then
	cp "$ICON" "$STAGE/usr/share/pixmaps/revc-pi5.png"
fi

dpkg-deb --build --root-owner-group "$STAGE" "$DEB"
echo "Created: $DEB"
