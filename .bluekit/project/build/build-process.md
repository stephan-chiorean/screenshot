# Build Process

**File:** `build-app.sh`

**Type:** Bash script

## Purpose

Automates the creation of a properly structured, code-signed macOS .app bundle from the Swift Package Manager build output.

## Why Needed?

### Problem

**Swift Package Manager output:**
```
.build/release/LiquidGlassShot  (bare executable)
```

**Properties:**
- Unix executable file
- No bundle structure
- No Info.plist association
- Cannot request macOS permissions
- Not recognized as "app" by system

### Solution

**build-app.sh creates:**
```
LiquidGlassShot.app/
├── Contents/
│   ├── Info.plist
│   ├── MacOS/
│   │   └── LiquidGlassShot
│   └── LiquidGlassShot.entitlements
```

**Properties:**
- Proper app bundle structure
- Info.plist with metadata
- Code signed with entitlements
- Recognized as macOS app
- Can request Screen Recording permission

## Build Script Breakdown

### Full Script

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

### Step-by-Step

#### 1. Error Handling

```bash
set -e
```

**Purpose:** Exit immediately if any command fails

**Effect:** Script stops at first error (don't create broken .app)

#### 2. Build Release Executable

```bash
swift build -c release
```

**Does:**
- Builds Swift package in release configuration
- Full optimizations (-O)
- Outputs to `.build/release/LiquidGlassShot`

**Why release?**
- Faster runtime performance
- Smaller binary size
- Production-ready

#### 3. Define Paths

```bash
APP_NAME="LiquidGlassShot"
APP_BUNDLE="$APP_NAME.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"
```

**Establishes structure:**
```
LiquidGlassShot.app/
└── Contents/
    ├── MacOS/      (executable)
    └── Resources/  (assets, if any)
```

#### 4. Clean Previous Build

```bash
rm -rf "$APP_BUNDLE"
```

**Purpose:** Remove old .app bundle if exists

**Why needed:** Ensure fresh build (no stale files)

#### 5. Create Directory Structure

```bash
mkdir -p "$MACOS"
mkdir -p "$RESOURCES"
```

**Creates:**
- `LiquidGlassShot.app/Contents/MacOS/`
- `LiquidGlassShot.app/Contents/Resources/`

**`-p` flag:** Create parent directories if needed, don't error if exists

#### 6. Copy Executable

```bash
cp ".build/release/$APP_NAME" "$MACOS/"
```

**Source:** `.build/release/LiquidGlassShot`

**Destination:** `LiquidGlassShot.app/Contents/MacOS/LiquidGlassShot`

**Result:** Executable embedded in bundle

#### 7. Copy Info.plist

```bash
cp "Sources/LiquidGlassShot/Info.plist" "$CONTENTS/Info.plist"
```

**Source:** `Sources/LiquidGlassShot/Info.plist`

**Destination:** `LiquidGlassShot.app/Contents/Info.plist`

**Required:** Every app bundle must have Info.plist

#### 8. Copy Entitlements

```bash
cp "LiquidGlassShot.entitlements" "$CONTENTS/"
```

**Purpose:** Keep entitlements with bundle (for reference)

**Not required:** Entitlements embedded in signature, not read from here

**Useful for:** Debugging, documentation

#### 9. Code Sign

```bash
codesign --force --deep --sign - \
    --entitlements "$CONTENTS/LiquidGlassShot.entitlements" \
    "$APP_BUNDLE"
```

**Flags explained:**

**`--force`**
- Overwrite existing signature (if re-signing)

**`--deep`**
- Sign all nested code (frameworks, executables)

**`--sign -`**
- Use ad-hoc signature (no certificate)
- Sufficient for local development
- Not sufficient for distribution

**`--entitlements`**
- Embed entitlements in signature
- Required for permissions to work

**`$APP_BUNDLE`**
- Sign entire .app bundle

#### 10. Success Message

```bash
echo "✅ App bundle created: $APP_BUNDLE"
echo "To run: open $APP_BUNDLE"
```

**User-friendly feedback** showing next steps

## Usage

### Build and Create App Bundle

```bash
./build-app.sh
```

**Output:**
```
Building LiquidGlassShot...
Build complete! (... compilation messages ...)
Signing app...
✅ App bundle created: LiquidGlassShot.app
To run: open LiquidGlassShot.app
```

### Run the App

```bash
open LiquidGlassShot.app
```

**OR** double-click `LiquidGlassShot.app` in Finder

### Clean Build

```bash
swift package clean
./build-app.sh
```

## Build Artifacts

### After Running build-app.sh

```
.build/
├── release/
│   └── LiquidGlassShot  (executable)

LiquidGlassShot.app/
├── Contents/
│   ├── Info.plist
│   ├── MacOS/
│   │   └── LiquidGlassShot
│   ├── LiquidGlassShot.entitlements
│   └── Resources/  (empty)
```

### File Sizes (Typical)

- Executable: ~500 KB - 2 MB (release build)
- Info.plist: ~1 KB
- Total .app bundle: ~500 KB - 2 MB

## Development Workflow

### Rapid Iteration (Development)

```bash
# Quick testing without .app bundle
swift run

# OR in Xcode
open Package.swift
# Press Cmd+R
```

**Fast:** No app bundle creation, just run executable

**Limitation:** Cannot test permissions (Screen Recording)

### Full Build (Testing Permissions)

```bash
./build-app.sh
open LiquidGlassShot.app
```

**Complete:** Full app bundle with permissions

**Slower:** Build + package + sign

**Use when:** Testing Screen Recording permission, final testing

### Hybrid Approach

**Develop with:** `swift run` or Xcode

**Test with:** `./build-app.sh` when needed

**Best of both:** Fast iteration + full testing when required

## Code Signing Deep Dive

### Ad-Hoc Signing (Development)

```bash
codesign --sign -
```

**What it does:**
- Creates local signature (not from certificate)
- Valid only on your Mac
- Sufficient for local development

**What it enables:**
- Screen Recording permission
- App Sandbox enforcement
- Entitlements activation

**What it doesn't enable:**
- Distribution to other Macs (Gatekeeper blocks)
- Notarization
- Mac App Store submission

### Developer ID Signing (Distribution)

```bash
codesign --sign "Developer ID Application: Your Name (TEAMID)" \
    --entitlements LiquidGlassShot.entitlements \
    --options runtime \
    LiquidGlassShot.app
```

**Requires:**
- Apple Developer account ($99/year)
- Developer ID certificate installed

**Enables:**
- Distribution outside Mac App Store
- Gatekeeper allows app to run
- Notarization (with additional steps)

**Hardened Runtime:**
- `--options runtime` required for notarization
- Enables additional security restrictions

## Verification

### Check Signature

```bash
codesign -dvv LiquidGlassShot.app
```

**Output:**
```
Executable=/Users/.../LiquidGlassShot.app/Contents/MacOS/LiquidGlassShot
Identifier=com.yourcompany.LiquidGlassShot
Format=app bundle with Mach-O universal (x86_64 arm64)
CodeDirectory v=20500 size=... flags=...
Signature size=...
Signed Time=...
Info.plist entries=...
TeamIdentifier=not set
Sealed Resources=none
Internal requirements count=0 size=...
```

### Check Entitlements

```bash
codesign -d --entitlements - LiquidGlassShot.app
```

**Output:** XML showing embedded entitlements

### Verify Bundle Structure

```bash
ls -R LiquidGlassShot.app
```

**Should show:**
```
Contents/
Contents/Info.plist
Contents/MacOS/
Contents/MacOS/LiquidGlassShot
```

## Troubleshooting

### "App is damaged and can't be opened"

**Cause:** Signature invalid or Gatekeeper blocking

**Fix:**
```bash
# Allow app to run (bypass Gatekeeper)
xattr -cr LiquidGlassShot.app

# OR re-sign
./build-app.sh
```

### "LiquidGlassShot can't be opened because it is not a file"

**Cause:** .app bundle is actually a directory (expected)

**Fix:** Use `open` command or double-click in Finder

```bash
open LiquidGlassShot.app  # Correct
./LiquidGlassShot.app     # Wrong
```

### Screen Recording Permission Not Working

**Cause:** App not code signed with entitlements

**Fix:**
```bash
# Rebuild with signing
./build-app.sh

# Check entitlements embedded
codesign -d --entitlements - LiquidGlassShot.app
```

### Build Fails with "Swift Package Manager Error"

**Cause:** Dependency resolution failure, compilation error

**Fix:**
```bash
# Update dependencies
swift package update

# Clean and rebuild
swift package clean
./build-app.sh
```

## Distribution

### Local Distribution

**Share .app bundle:**
```bash
zip -r LiquidGlassShot.zip LiquidGlassShot.app
```

**Recipient must:**
- macOS 13+ (or minimum version from Info.plist)
- Grant Screen Recording permission
- Bypass Gatekeeper (ad-hoc signed)

### Notarization (Recommended for Distribution)

1. **Developer ID sign:**
   ```bash
   codesign --sign "Developer ID Application: ..." \
       --options runtime \
       --entitlements LiquidGlassShot.entitlements \
       LiquidGlassShot.app
   ```

2. **Create zip:**
   ```bash
   ditto -c -k --keepParent LiquidGlassShot.app LiquidGlassShot.zip
   ```

3. **Submit for notarization:**
   ```bash
   xcrun notarytool submit LiquidGlassShot.zip \
       --apple-id "your@email.com" \
       --password "app-specific-password" \
       --team-id "TEAMID" \
       --wait
   ```

4. **Staple ticket:**
   ```bash
   xcrun stapler staple LiquidGlassShot.app
   ```

**Result:** App can be distributed, runs without Gatekeeper warnings

## Future Enhancements

### 1. Icon Support

```bash
# In build-app.sh, add:
# Copy icon file
cp "AppIcon.icns" "$RESOURCES/"
```

### 2. Version from Git

```bash
# Auto-version from git tags
VERSION=$(git describe --tags --abbrev=0 || echo "1.0.0")
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" "$CONTENTS/Info.plist"
```

### 3. Debug vs Release

```bash
# Accept argument for configuration
CONFIG=${1:-release}
swift build -c $CONFIG
```

**Usage:** `./build-app.sh debug`

### 4. DMG Creation

```bash
# After building, create DMG
hdiutil create -volname "LiquidGlassShot" \
    -srcfolder LiquidGlassShot.app \
    -ov -format UDZO \
    LiquidGlassShot.dmg
```

### 5. Automatic Notarization

Integrate notarization into build script for seamless distribution.

## Resources

**Apple Documentation:**
- [App Bundle Structure](https://developer.apple.com/library/archive/documentation/CoreFoundation/Conceptual/CFBundles/BundleTypes/BundleTypes.html)
- [Code Signing Guide](https://developer.apple.com/library/archive/documentation/Security/Conceptual/CodeSigningGuide/)
- [Notarizing macOS Software](https://developer.apple.com/documentation/security/notarizing_macos_software_before_distribution)
