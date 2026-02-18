#!/bin/bash

set -e

echo "Building LiquidGlassShot..."

# Build the executable
swift build -c release

# Create app bundle structure
APP_NAME="LiquidGlassShot"
APP_BUNDLE="$APP_NAME.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

# Clean previous build
rm -rf "$APP_BUNDLE"

# Create directories
mkdir -p "$MACOS"
mkdir -p "$RESOURCES"

# Copy executable
cp ".build/release/$APP_NAME" "$MACOS/"

# Copy Info.plist
cp "Sources/LiquidGlassShot/Info.plist" "$CONTENTS/Info.plist"

# Copy entitlements (will be used for signing)
cp "LiquidGlassShot.entitlements" "$CONTENTS/"

# Sign the app with Apple Development certificate (provides stable identity)
echo "Signing app..."
SIGNING_IDENTITY="Apple Development: stephan.chiorean@yahoo.com (844LJDT2CC)"
codesign --force --deep --sign "$SIGNING_IDENTITY" --entitlements "$CONTENTS/LiquidGlassShot.entitlements" "$APP_BUNDLE"

echo "✅ App bundle created: $APP_BUNDLE"
echo "To run: open $APP_BUNDLE"
