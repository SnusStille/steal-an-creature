#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p build
blender -b assets/bushfox/MossyBushfox.blend -t 4 --python-exit-code 1 -P art/bushfox/reel.py > build/reel.log 2>&1
ffmpeg -v error -y -framerate 15 -i build/reel/%04d.png -an -vf 'hqdn3d=3:2:4:3' -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags +faststart assets/bushfox/previews/Bushfox.mp4
