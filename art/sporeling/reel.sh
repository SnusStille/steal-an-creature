#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
blender -b assets/sporeling/SporelingFrog.blend -t 4 --python-exit-code 1 -P art/sporeling/reel.py
duration=$(find build/frogreel -name '*.png' | wc -l | awk '{print ($1/15)-.75}')
ffmpeg -loglevel error -y -framerate 15 -i build/frogreel/%04d.png -i assets/audio/Plaza.ogg \
  -vf 'hqdn3d=3:2:4:3' -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags +faststart \
  -af "afade=t=out:st=$duration:d=0.75" -shortest -c:a aac assets/sporeling/previews/Sporeling.mp4
