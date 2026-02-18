# Info.plist

**File:** `Sources/LiquidGlassShot/Info.plist`

**Type:** XML property list (.plist)

## Purpose

Defines app metadata, configuration, and privacy permission descriptions required by macOS. Every macOS app bundle must have an Info.plist file.

## What Is Info.plist?

**Info.plist** contains essential app information:
- Bundle identifier
- App version
- Display name
- Icon file
- Required permissions (with user-facing descriptions)
- System capabilities

**macOS reads this file when:**
- App is launched
- Displaying app in Finder
- Requesting permissions
- System Settings (Privacy & Security)

## Expected Structure

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <!-- Bundle Identifier -->
    <key>CFBundleIdentifier</key>
    <string>com.yourcompany.LiquidGlassShot</string>

    <!-- App Name -->
    <key>CFBundleName</key>
    <string>LiquidGlassShot</string>

    <!-- Display Name -->
    <key>CFBundleDisplayName</key>
    <string>LiquidGlassShot</string>

    <!-- Version -->
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>

    <!-- Build Number -->
    <key>CFBundleVersion</key>
    <string>1</string>

    <!-- Executable Name -->
    <key>CFBundleExecutable</key>
    <string>LiquidGlassShot</string>

    <!-- Package Type -->
    <key>CFBundlePackageType</key>
    <string>APPL</string>

    <!-- Minimum macOS Version -->
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>

    <!-- Screen Recording Permission Description -->
    <key>NSScreenCaptureDescription</key>
    <string>This app needs screen recording permission to capture screenshots.</string>

    <!-- High Resolution Capable -->
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
```

## Key Properties Explained

### Bundle Identifier

```xml
<key>CFBundleIdentifier</key>
<string>com.yourcompany.LiquidGlassShot</string>
```

**Format:** Reverse domain name notation

**Purpose:**
- Uniquely identifies app on system
- Used by UserDefaults (preferences stored under this ID)
- Used by TCC database (permission tracking)
- Used by code signing

**Convention:**
```
com.[company].[appname]
com.example.LiquidGlassShot
```

**Must be unique** across all apps on the system

### App Name

```xml
<key>CFBundleName</key>
<string>LiquidGlassShot</string>
```

**Purpose:** Internal app name

**Usage:**
- Process name in Activity Monitor
- Used by system APIs

**Convention:** No spaces, CamelCase

### Display Name

```xml
<key>CFBundleDisplayName</key>
<string>LiquidGlassShot</string>
```

**Purpose:** User-facing app name

**Usage:**
- Shown in Finder
- Shown in Dock
- Shown in menu bar

**Can include spaces:** "Liquid Glass Shot"

### Version Strings

```xml
<key>CFBundleShortVersionString</key>
<string>1.0</string>

<key>CFBundleVersion</key>
<string>1</string>
```

**CFBundleShortVersionString:**
- User-facing version (marketing version)
- Format: `MAJOR.MINOR.PATCH`
- Examples: `1.0`, `1.0.1`, `2.0`

**CFBundleVersion:**
- Build number (internal version)
- Increments with each build
- Format: Integer or `MAJOR.MINOR.PATCH.BUILD`
- Examples: `1`, `2`, `3`, `1.0.0.42`

**Usage:**
- App Store updates
- Version comparison
- About window

### Executable Name

```xml
<key>CFBundleExecutable</key>
<string>LiquidGlassShot</string>
```

**Purpose:** Name of executable file in `Contents/MacOS/`

**Must match:** Actual executable file name

**Structure:**
```
LiquidGlassShot.app/
└── Contents/
    ├── Info.plist (CFBundleExecutable: "LiquidGlassShot")
    └── MacOS/
        └── LiquidGlassShot  ← This file
```

### Package Type

```xml
<key>CFBundlePackageType</key>
<string>APPL</string>
```

**Purpose:** Identifies bundle type

**Values:**
- `APPL` - Application
- `FMWK` - Framework
- `BNDL` - Bundle/Plugin

**LiquidGlassShot:** `APPL` (standard app)

### Minimum System Version

```xml
<key>LSMinimumSystemVersion</key>
<string>13.0</string>
```

**Purpose:** Minimum macOS version required

**Format:** `MAJOR.MINOR` (e.g., `13.0` = macOS Ventura)

**Enforcement:**
- macOS prevents launch on older versions
- Shows error: "requires macOS 13.0 or later"

**Should match:** Platform requirement in Package.swift

**Current Issue:** Info.plist says 13.0, but code requires 14.0 (ScreenCaptureKit API)

### High Resolution Capable

```xml
<key>NSHighResolutionCapable</key>
<true/>
```

**Purpose:** Enables Retina display support

**When true:**
- App renders at full Retina resolution
- Sharp text and graphics on Retina displays

**When false:**
- App rendered at 1x, scaled up (blurry)

**Should always be true** for modern apps

## Privacy Permissions

### Screen Capture Description

```xml
<key>NSScreenCaptureDescription</key>
<string>This app needs screen recording permission to capture screenshots.</string>
```

**Purpose:** Explains why app needs Screen Recording permission

**Shown:**
- In system permission dialog
- In System Settings → Privacy & Security → Screen Recording

**Required:** Yes (app crashes or permission denied if missing)

**Best practices:**
- Clear, concise explanation
- Describes specific use case
- User-friendly language

**Example messages:**
```xml
<!-- Good -->
<string>LiquidGlassShot captures screenshots to save to your project folders.</string>

<!-- Better -->
<string>This app needs screen recording permission to capture screenshots and save them to your selected project folder.</string>

<!-- Too technical -->
<string>Required by ScreenCaptureKit API for SCScreenshotManager.</string>
```

### Other Privacy Keys (Not Used)

```xml
<!-- Camera Access -->
<key>NSCameraUsageDescription</key>
<string>...</string>

<!-- Microphone Access -->
<key>NSMicrophoneUsageDescription</key>
<string>...</string>

<!-- Location -->
<key>NSLocationUsageDescription</key>
<string>...</string>

<!-- Contacts -->
<key>NSContactsUsageDescription</key>
<string>...</string>
```

**LiquidGlassShot only needs:** `NSScreenCaptureDescription`

## Icon Configuration

### App Icon (Not Currently Configured)

```xml
<key>CFBundleIconFile</key>
<string>AppIcon</string>

<key>CFBundleIconName</key>
<string>AppIcon</string>
```

**Would reference:** `Assets.xcassets/AppIcon.appiconset`

**Current:** No app icon (uses default macOS app icon)

**To add:**
1. Create `Assets.xcassets/AppIcon.appiconset`
2. Add icon files (1024x1024, 512x512, 256x256, etc.)
3. Add `CFBundleIconFile` to Info.plist
4. Include in Package.swift resources

## Document Types (Future)

### If Supporting .png File Opening

```xml
<key>CFBundleDocumentTypes</key>
<array>
    <dict>
        <key>CFBundleTypeName</key>
        <string>PNG Image</string>

        <key>CFBundleTypeRole</key>
        <string>Viewer</string>

        <key>LSItemContentTypes</key>
        <array>
            <string>public.png</string>
        </array>
    </dict>
</array>
```

**Would allow:** Double-click .png files to open in LiquidGlassShot

**Not needed currently** (app doesn't open files, only saves)

## URL Schemes (Future)

### If Supporting URL Actions

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>com.yourcompany.LiquidGlassShot</string>

        <key>CFBundleURLSchemes</key>
        <array>
            <string>liquidglassshot</string>
        </array>
    </dict>
</array>
```

**Would enable:** `liquidglassshot://capture` URLs

**Use case:** Trigger captures from browser, scripts, other apps

## Build Integration

### Package.swift

```swift
resources: [
    .process("Info.plist")
]
```

**Purpose:** Include Info.plist in bundle

### build-app.sh

```bash
# Copy Info.plist
cp "Sources/LiquidGlassShot/Info.plist" "$CONTENTS/Info.plist"
```

**Destination:** `LiquidGlassShot.app/Contents/Info.plist`

**Required:** Every .app bundle must have Info.plist in Contents/

## Debugging Info.plist

### View in App Bundle

```bash
cat LiquidGlassShot.app/Contents/Info.plist
```

### Validate

```bash
plutil -lint LiquidGlassShot.app/Contents/Info.plist
```

**Output:**
- `OK` - Valid plist
- `ERROR` - Syntax error (shows line number)

### Extract Specific Value

```bash
defaults read LiquidGlassShot.app/Contents/Info CFBundleIdentifier
```

**Output:** `com.yourcompany.LiquidGlassShot`

## Common Issues

### 1. Missing CFBundleIdentifier

**Error:** App won't launch or permissions don't work

**Fix:** Add bundle identifier

### 2. Missing NSScreenCaptureDescription

**Error:** App crashes when requesting Screen Recording permission

**Fix:** Add description key

### 3. Wrong LSMinimumSystemVersion

**Error:** App crashes on older macOS versions

**Fix:** Match minimum version to actual requirements

### 4. Info.plist Not Copied

**Error:** App has no Info.plist in bundle

**Fix:** Run `build-app.sh` (copies Info.plist)

## Version Management

### Semantic Versioning

**Pattern:** `MAJOR.MINOR.PATCH`

**Increments:**
- **MAJOR:** Breaking changes (1.0 → 2.0)
- **MINOR:** New features (1.0 → 1.1)
- **PATCH:** Bug fixes (1.0.0 → 1.0.1)

**CFBundleShortVersionString:**
```xml
<string>1.0.0</string>  <!-- Public version -->
```

**CFBundleVersion:**
```xml
<string>42</string>  <!-- Internal build number -->
```

### Automated Version Bumping

**Future enhancement:**
```bash
#!/bin/bash
# bump-version.sh

VERSION=$(git describe --tags --abbrev=0)
BUILD=$(git rev-list --count HEAD)

/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $VERSION" Info.plist
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $BUILD" Info.plist
```

## Localization (Future)

### Display Name Localization

**Info.plist:**
```xml
<key>CFBundleDisplayName</key>
<string>LiquidGlassShot</string>
```

**InfoPlist.strings (en):**
```
CFBundleDisplayName = "LiquidGlassShot";
```

**InfoPlist.strings (es):**
```
CFBundleDisplayName = "Captura de Vidrio Líquido";
```

**Permission descriptions can also be localized**

## Resources

**Apple Documentation:**
- [Info.plist Keys](https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/)
- [Core Foundation Keys](https://developer.apple.com/documentation/bundleresources/information_property_list)
- [Privacy Keys](https://developer.apple.com/documentation/bundleresources/information_property_list/protected_resources)
