#!/bin/bash

set -e

echo "Rebuilding LiquidGlassShot binary (preserving app bundle signature)..."

# Build just the executable
swift build -c release

# Check if app bundle exists
if [ ! -d "LiquidGlassShot.app" ]; then
    echo "❌ App bundle not found. Run ./build-app.sh first."
    exit 1
fi

# Kill the app if running
killall LiquidGlassShot 2>/dev/null || true

# Replace just the binary (don't touch the signed bundle)
cp ".build/release/LiquidGlassShot" "LiquidGlassShot.app/Contents/MacOS/"

echo "✅ Binary updated (signature preserved)"
echo "To run: open LiquidGlassShot.app"
