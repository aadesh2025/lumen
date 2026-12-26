#!/bin/bash
# Build the Qt 6 runner (login preview + picker app) from source.
set -e
cd "$(dirname "$(readlink -f "$0")")/.."
BUILD_DIR="${BUILD_DIR:-/tmp/opencode/lumen-qt-build}"
cmake -S tools/qt -B "$BUILD_DIR" >/dev/null
cmake --build "$BUILD_DIR" -j2 >/dev/null
if [ -d sddm/lumen ]; then
    install -m 0755 "$BUILD_DIR/lumen-qt6" bin/lumen-qt6
    echo "Built bin/lumen-qt6"
else
    echo "Built $BUILD_DIR/lumen-qt6"
fi
