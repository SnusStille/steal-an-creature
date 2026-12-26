#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
export PATH="$PWD/build/bin:$PATH"
if command -v sha256sum >/dev/null; then sha256sum -c docs/assets.sha256; else shasum -a 256 -c docs/assets.sha256; fi
luau-compile --null src/*/*.luau tools/*.luau tests/*.luau
rojo build default.project.json -o build/base.rbxl
lune run tools/build
for test in place pasture mesh art audio collapse rules facility exchange storage server client; do
    lune run "tests/$test"
done
