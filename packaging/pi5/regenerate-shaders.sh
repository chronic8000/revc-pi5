#!/bin/sh
# Regenerate embedded GLSL inc files for librw and reVC neo shaders.
set -e
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

make -C "$ROOT/vendor/librw/src/gl/shaders"

SHADER_DIR="$ROOT/src/extras/shaders"
cd "$SHADER_DIR"
mkdir -p obj
for frag in simple.frag neoVehicle.frag neoWorldVC.frag neoGloss.frag; do
	sh makeinc_glsl.sh "$frag"
done

echo "Shader inc files regenerated."
