# First-Time Setup Guide

Complete setup instructions for new developers or fresh environment.

## Prerequisites

### Required Software

#### 1. Xcode

**Version:** 15.0 or later (for Swift 5.9+)

**Check if installed:**
```bash
xcode-select -p
```

**Install:**
1. Download from Mac App Store
2. Open Xcode once to accept license
3. Install command line tools:
   ```bash
   xcode-select --install
   ```

#### 2. macOS Version

**Minimum:** macOS 13.0 (Ventura)
**Recommended:** macOS 14.0+ (Sonoma) for simplified ScreenCaptureKit API

**Check version:**
```bash
sw_vers
```

### Optional Tools

#### Git

**Check if installed:**
```bash
git --version
```

**Usually pre-installed** with Xcode Command Line Tools

## Initial Setup

### Step 1: Clone/Download Repository

**If using Git:**
```bash
cd ~/Documents/projects
git clone [repository-url] Screenshot
cd Screenshot
```

**If downloaded as ZIP:**
```bash
# Extract ZIP
cd ~/Documents/projects/Screenshot
```

### Step 2: Verify Project Structure

```bash
ls -la
```

**Expected files:**
```
Package.swift                  # Swift Package Manager manifest
LiquidGlassShot.entitlements  # App permissions
build-app.sh                   # Build script
Sources/                       # Source code
  └── LiquidGlassShot/
      ├── Info.plist
      ├── LiquidGlassShotApp.swift
      └── ...
```

### Step 3: Resolve Dependencies

Swift Package Manager automatically resolves dependencies when you first build.

**Verify Package.swift:**
```bash
cat Package.swift
```

**Should show dependency:**
```swift
dependencies: [
    .package(url: "https://github.com/sindresorhus/KeyboardShortcuts", from: "1.14.0")
]
```

**Manually resolve (optional):**
```bash
swift package resolve
```

**Expected output:**
```
Fetching https://github.com/sindresorhus/KeyboardShortcuts
Fetched https://github.com/sindresorhus/KeyboardShortcuts (0.5s)
Creating working copy for https://github.com/sindresorhus/KeyboardShortcuts
Working copy of https://github.com/sindresorhus/KeyboardShortcuts resolved at 1.14.0
```

### Step 4: Make Build Script Executable

```bash
chmod +x build-app.sh
```

**Verify:**
```bash
ls -l build-app.sh
```

**Should show:** `-rwxr-xr-x` (executable permissions)

### Step 5: First Build

```bash
./build-app.sh
```

**Expected output:**
```
Building LiquidGlassShot...
[Build messages...]
Signing app...
LiquidGlassShot.app: signed app bundle with Mach-O universal (x86_64 arm64)
✅ App bundle created: LiquidGlassShot.app
To run: open LiquidGlassShot.app
```

**If errors occur:** See [Troubleshooting](#troubleshooting) section below

### Step 6: Verify .app Bundle Created

```bash
ls -la LiquidGlassShot.app
```

**Expected structure:**
```
LiquidGlassShot.app/
└── Contents/
    ├── Info.plist
    ├── MacOS/
    │   └── LiquidGlassShot
    └── LiquidGlassShot.entitlements
```

**Check bundle:**
```bash
ls -R LiquidGlassShot.app
```

### Step 7: Launch App First Time

```bash
open LiquidGlassShot.app
```

**What happens:**
1. macOS verifies code signature
2. App launches
3. Shows main window
4. **May show permission dialogs** (see next step)

### Step 8: Grant Permissions

#### Screen Recording Permission

**On first capture attempt:**
1. App requests Screen Recording permission
2. macOS shows system dialog:
   ```
   "LiquidGlassShot" would like to record this screen.

   This app needs screen recording permission to capture screenshots.

   [Deny]  [OK]
   ```
3. Click **OK**

**Alternatively, grant manually:**
1. Open System Settings
2. Privacy & Security → Screen Recording
3. Toggle ON for LiquidGlassShot

**Verify path shown:**
```
/Users/[your-username]/Documents/projects/Screenshot/LiquidGlassShot.app
```

**If path is different:** See [Troubleshooting: Wrong App Path](#wrong-app-path)

### Step 9: Select Target Folder

**In app:**
1. Click **"Select"** button in Target Folder row
2. Choose folder where screenshots should be saved
3. Folder path appears in UI

**Recommendation:** Create dedicated folder:
```bash
mkdir -p ~/Documents/Screenshots
```

Then select this folder in the app.

### Step 10: Test Screenshot Capture

**Method 1: Keyboard Shortcut**
```
Press: Cmd+Shift+6 (default)
```

**Method 2: Future UI button** (if implemented)

**Expected behavior:**
1. Screen flashes (indicates capture)
2. HUD preview appears showing screenshot
3. HUD shows "Saved to [folder]"
4. HUD auto-dismisses after 2 seconds

**Verify screenshot saved:**
```bash
ls -lt ~/Documents/Screenshots | head
```

Should show new `.png` file with timestamp.

### Step 11: Customize Keyboard Shortcut (Optional)

**In app:**
1. Press `Cmd+,` to open Settings
2. Click keyboard shortcut recorder field
3. Press your desired shortcut (e.g., `Cmd+Shift+5`)
4. Close Settings

**Test new shortcut:**
Press your custom shortcut → screenshot should capture

## Opening in Xcode

### For Development (Editing Code)

```bash
open Package.swift
```

**What happens:**
1. Xcode opens project
2. Swift Package Manager resolves dependencies
3. Project structure appears in sidebar

**Xcode project structure:**
```
LiquidGlassShot/
├── Sources/
│   └── LiquidGlassShot/
│       ├── Core/
│       ├── HUD/
│       └── *.swift files
├── Package.swift
└── Dependencies/
    └── KeyboardShortcuts/
```

### Building from Xcode

**Build and run:**
1. Select "LiquidGlassShot" scheme (top toolbar)
2. Press `Cmd+R`

**Important:** Xcode builds to DerivedData, not project root.

**For permission testing:** Still use `./build-app.sh` (see [Development Workflow](./development-workflow.md))

## Verification Checklist

After initial setup, verify:

- [ ] **Build succeeds:** `./build-app.sh` completes without errors
- [ ] **App bundle exists:** `ls LiquidGlassShot.app` shows directory
- [ ] **App launches:** `open LiquidGlassShot.app` starts app
- [ ] **Main window visible:** Shows status for folder, permission, shortcut
- [ ] **Permission granted:** System Settings → Screen Recording shows LiquidGlassShot enabled
- [ ] **Target folder set:** Folder path visible in app UI
- [ ] **Screenshot works:** Cmd+Shift+6 captures and saves
- [ ] **HUD appears:** Shows preview after capture
- [ ] **File saved:** Screenshot exists in target folder

**If any step fails:** See Troubleshooting below

## Troubleshooting

### Build Fails: Command Not Found

**Error:**
```
swift: command not found
```

**Solution:**
```bash
# Install Xcode Command Line Tools
xcode-select --install

# Verify Swift installed
swift --version
```

### Build Fails: Dependency Resolution

**Error:**
```
error: Dependencies could not be resolved
```

**Solution:**
```bash
# Update dependencies
swift package update

# Clear package cache
rm -rf .build
rm Package.resolved
swift package resolve
```

### Build Fails: Compilation Error

**Error:** Swift compilation errors in source files

**Solution:**
1. Check git status (are you on correct branch?)
2. Pull latest changes
3. Clean build:
   ```bash
   swift package clean
   ./build-app.sh
   ```

### Wrong App Path in System Settings

**Problem:** System Settings shows DerivedData path or wrong location

**Why:** You previously launched from Xcode or different location

**Solution:**
```bash
# 1. Remove from System Settings
# Go to: Privacy & Security → Screen Recording
# Click (-) to remove LiquidGlassShot

# 2. OR reset TCC database
tccutil reset ScreenCapture

# 3. Clean all builds
rm -rf LiquidGlassShot.app
rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*

# 4. Rebuild at project root
./build-app.sh

# 5. Launch and re-grant permission
open LiquidGlassShot.app
```

### Permission Request Never Appears

**Problem:** App doesn't prompt for Screen Recording permission

**Possible causes:**
1. App not code-signed
2. Info.plist missing `NSScreenCaptureDescription`
3. Entitlements not embedded

**Solution:**
```bash
# Verify signature
codesign -dvv LiquidGlassShot.app

# Should show:
# Signature=adhoc
# Sealed Resources=none

# Verify entitlements
codesign -d --entitlements - LiquidGlassShot.app

# Should show App Sandbox entitlements

# If missing, rebuild
./build-app.sh
```

### Screenshots Not Saving

**Problem:** Capture succeeds but file not in folder

**Check:**
1. **Target folder selected?** Look in app UI
2. **Folder still exists?** Might have been deleted
3. **Permission to write?** Check folder permissions

**Solution:**
```bash
# Verify folder writable
ls -ld ~/Documents/Screenshots
# Should show: drwxr-xr-x (write permission)

# Test writing
touch ~/Documents/Screenshots/test.txt
# Should succeed

# Reselect folder in app if needed
```

### HUD Not Appearing

**Problem:** Screenshot saves but no preview shows

**Cause:** HUD window creation might fail

**Debug:**
1. Check Console.app for error messages
2. Look for window creation errors

**Workaround:** Screenshot still saves, HUD is cosmetic

### Xcode Can't Open Package.swift

**Problem:** Double-clicking Package.swift opens TextEdit

**Solution:**
```bash
# Right-click Package.swift
# Open With → Xcode

# OR from terminal
open -a Xcode Package.swift
```

## Clean Reinstall

If everything is broken, start from scratch:

```bash
# 1. Remove all builds
rm -rf LiquidGlassShot.app
rm -rf .build
rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*

# 2. Remove package resolution
rm Package.resolved

# 3. Reset permissions
tccutil reset ScreenCapture

# 4. Resolve dependencies
swift package resolve

# 5. Build fresh
./build-app.sh

# 6. Launch
open LiquidGlassShot.app

# 7. Grant permission when prompted

# 8. Select target folder

# 9. Test capture
```

## Next Steps

After successful setup:

1. **Read [Development Workflow](./development-workflow.md)** for day-to-day development
2. **Read [System Settings Setup](./system-settings-setup.md)** for permission details
3. **Explore architecture docs** in `.bluekit/project/`
4. **Make code changes** and test with `./build-app.sh`

## Quick Reference Commands

```bash
# Build and run
./build-app.sh && open LiquidGlassShot.app

# Clean everything
rm -rf LiquidGlassShot.app .build

# Open in Xcode
open Package.swift

# Rebuild from Xcode
# Press Cmd+R

# Reset permissions
tccutil reset ScreenCapture

# Check signature
codesign -dvv LiquidGlassShot.app

# Check entitlements
codesign -d --entitlements - LiquidGlassShot.app

# View recent screenshots
ls -lt ~/Documents/Screenshots | head
```

## Getting Help

**Issues:**
- Check Console.app for errors
- Check Xcode build output
- See [Development Workflow](./development-workflow.md)
- See [Architecture documentation](../README.md)

**Common problems:**
- Wrong app in System Settings → [Development Workflow](./development-workflow.md#system-settings-recognition-problem)
- Permission denied → Verify code signing and entitlements
- Build failures → Clean and rebuild
