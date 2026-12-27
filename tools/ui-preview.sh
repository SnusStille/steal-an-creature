#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
HUD_PREVIEW=1 lune run tests/client
for i in {1..6};do
    convert "assets/portraits/$i.png" -channel RGB -fill black -colorize 100 "build/portrait-mask-$i.png"
done
for pic in HUD Training Menu Backpack BagMobile Index;do inkscape "build/$pic.svg" -o "docs/$pic.png"; done
