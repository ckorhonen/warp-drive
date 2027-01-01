#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/ViewerCheck
xcrun swiftc -swift-version 5 -O Shared/FlightRenderer.swift Viewer/FrameExporter.swift Tests/ViewerCheck.swift -framework AppKit -framework MetalKit -o build/ViewerCheck/export
cp Resources/Flight.msl build/ViewerCheck/
cp Resources/Horizon.lut build/ViewerCheck/
OUTPUT_DIR="${OUTPUT_DIR:-build/ViewerCheck/frames}"
mkdir -p "$OUTPUT_DIR"
build/ViewerCheck/export "$OUTPUT_DIR"
