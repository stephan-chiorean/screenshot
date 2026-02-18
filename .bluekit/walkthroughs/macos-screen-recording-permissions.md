---
id: macos-screen-recording-permissions
alias: macOS Screen Recording Permissions Fix
type: walkthrough
is_base: false
version: 1
tags:
  - macos
  - permissions
  - screen-recording
description: How to fix macOS apps not appearing in System Settings for Screen Recording permissions when built as Swift Package executables
complexity: moderate
format: guide
---
# macOS Screen Recording Permissions Fix

## The Problem

When running a macOS app that uses ScreenCaptureKit directly from Xcode as a Swift Package executable, the app doesn't appear in **System Settings → Privacy & Security → Screen Recording**. This prevents the app from requesting or being granted screen recording permissions.

### What We Observed
- Clicking "Capture Now" produced no permission prompt
- System Settings showed no entry for the app
- The app couldn't capture the screen due to missing permissions

## Root Cause

macOS's **TCC (Transparency, Consent, and Control)** system requires apps to be properly bundled as `.app` packages to track and manage permissions. Running executables directly from Xcode's build output bypasses this system.

**Key differences:**

| Running Method | TCC Recognition | Permissions Tracking |
|---------------|----------------|---------------------|
| Swift Package executable from Xcode | ❌ No | ❌ Not tracked |
| Proper `.app` bundle | ✅ Yes | ✅ Tracked in System Settings |

## The Solution

### 1. Build Proper .app Bundle

Create a build script that packages the executable into a proper macOS application bundle:

```bash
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

# Sign the app (required for screen recording permissions)
echo "Signing app..."
codesign --force --deep --sign - --entitlements "$CONTENTS/LiquidGlassShot.entitlements" "$APP_BUNDLE"

echo "✅ App bundle created: $APP_BUNDLE"
echo "To run: open $APP_BUNDLE"
```

### 2. Ensure Info.plist Contains Permission Descriptions

The `Info.plist` must include usage descriptions for Screen Recording:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDisplayName</key>
    <string>LiquidGlassShot</string>
    <key>CFBundleIdentifier</key>
    <string>com.liquidglassshot.app</string>
    <key>NSScreenCaptureDescription</key>
    <string>LiquidGlassShot needs access to record your screen to capture screenshots.</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <!-- Other keys... -->
</dict>
</plist>
```

**Key field:** `NSScreenCaptureDescription` - This is the message shown to users when the app requests Screen Recording permission.

### 3. Include Proper Entitlements

The entitlements file must enable App Sandbox with file access:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key>
    <true/>
    <key>com.apple.security.files.user-selected.read-write</key>
    <true/>
</dict>
</plist>
```

### 4. Code Sign the Bundle

Even for local development, the app must be code-signed:

```bash
codesign --force --deep --sign - --entitlements "$CONTENTS/LiquidGlassShot.entitlements" "$APP_BUNDLE"
```

The `-` sign identity uses ad-hoc signing (sufficient for local development). For distribution, use a valid Developer ID.

## Testing the Fix

### Build and Run

```bash
# Build the .app bundle
./build-app.sh

# Launch it
open LiquidGlassShot.app
```

### Verify Permission Request

1. In the running app, click **"Capture Now"**
2. macOS shows a system dialog: "LiquidGlassShot would like to record this screen"
3. Click **"Open System Settings"**
4. **System Settings → Privacy & Security → Screen Recording** now shows "LiquidGlassShot"
5. Enable the toggle
6. Quit and reopen the app
7. Capture should now work

## Why This Matters

macOS's security model requires:
- **Proper bundle structure** for TCC to recognize and track the app
- **Code signing** to verify app identity
- **Info.plist declarations** to explain why permissions are needed
- **Entitlements** to declare what the app can access

Without these, the app is just an anonymous executable that macOS won't allow to access sensitive APIs like screen recording.

## For Future Projects

When building macOS apps that need system permissions:

1. **Always use proper .app bundles** for testing permissions
2. **Include Info.plist** with appropriate usage description keys
3. **Code sign** even for development builds
4. **Test permission flows** with the bundled app, not the raw executable

### Common Permission Keys

| Permission | Info.plist Key |
|-----------|----------------|
| Screen Recording | `NSScreenCaptureDescription` |
| Camera | `NSCameraUsageDescription` |
| Microphone | `NSMicrophoneUsageDescription` |
| Contacts | `NSContactsUsageDescription` |
| Calendar | `NSCalendarsUsageDescription` |
| Location | `NSLocationUsageDescription` |

## Alternative: Full Xcode Project

For more complex projects, consider creating a traditional Xcode project instead of using Swift Package Manager alone:

1. **Xcode → File → New → Project → App**
2. This automatically creates proper bundle structure
3. Signing & Capabilities tab manages entitlements visually
4. Run directly from Xcode (Cmd+R) with proper bundling

The Swift Package Manager approach works great for libraries and command-line tools, but GUI apps with system permissions need the full app bundle treatment.
