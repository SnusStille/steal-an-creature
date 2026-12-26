#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p build
blender -b assets/golem/BarkGolem.blend -t 4 --python-exit-code 1 -P art/golem/reel.py > build/golem-reel.log 2>&1
ffmpeg -v error -y -framerate 15 -i build/golem-reel/%04d.png -an -vf 'hqdn3d=5:4:6:5' -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags +faststart assets/golem/previews/Golem.mp4
