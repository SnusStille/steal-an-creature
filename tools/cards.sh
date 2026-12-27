#!/usr/bin/env bash
# Render the BFX geometry and three editable character studies into an RGBA atlas.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p assets/portraits build
SAVE_BUSTS=1 SAMPLES=32 blender -b -t 6 --python-exit-code 1 -P art/portraits.py
montage assets/portraits/{1..6}.png -background none -tile 3x2 -geometry 112x96+0+0 -depth 8 RGBA:assets/portraits/forest.rgba
test "$(wc -c < assets/portraits/forest.rgba)" -eq 258048
