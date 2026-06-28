#!/bin/bash
# Native aarch64 build for Raspberry Pi 5 (Debian Trixie / Pi OS)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"

export CFLAGS="-mcpu=cortex-a76 -O3 -ffast-math -ftree-vectorize"
export CXXFLAGS="$CFLAGS"
export LDFLAGS="-Wl,-z,max-page-size=0x4000"

echo "=== reVC Pi5 native build ==="
echo "PAGE_SIZE: $(getconf PAGE_SIZE)"
echo "Compiler: $(gcc --version | head -1)"

if [ ! -f vendor/librw/premake5.lua ]; then
	echo "ERROR: vendor/librw missing. Run: git submodule update --init --recursive"
	exit 1
fi

if ! command -v premake5 >/dev/null 2>&1 || ! premake5 --version >/dev/null 2>&1; then
	echo "ERROR: aarch64 premake5 required (build from https://github.com/premake/premake-core)"
	exit 1
fi

find "$ROOT" -name '*.sh' -exec chmod +x {} \;
chmod +x "$ROOT/printHash.sh" "$ROOT/packaging/pi5/"*.sh "$ROOT/packaging/pi5/revc-pi5-launcher" 2>/dev/null || true
find "$ROOT/packaging" "$ROOT/src/extras/shaders" -type f \( -name '*.sh' -o -name 'revc-pi5-launcher' \) -exec sed -i 's/\r$//' {} + 2>/dev/null || true
sed -i 's/\r$//' "$ROOT/printHash.sh" 2>/dev/null || true

"$(dirname "$0")/regenerate-shaders.sh"
"$ROOT/printHash.sh" "$ROOT/src/extras/GitSHA1.cpp"

premake5 --with-librw --with-lto gmake
make -C build -j"$(nproc)" config=release_linux-arm64-librw_gl3_glfw-oal

BINARY="$ROOT/bin/linux-arm64-librw_gl3_glfw-oal/Release/reVC"
if [ ! -f "$BINARY" ]; then
	echo "ERROR: Build failed — binary not found at $BINARY"
	exit 1
fi

file "$BINARY"
echo "Build complete: $BINARY"
