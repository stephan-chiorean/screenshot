# System Settings & TCC Database Setup

Deep dive into how macOS System Settings tracks app permissions and how to manage them for development.

## Understanding macOS Permission System

### TCC (Transparency, Consent, and Control)

macOS uses a system called **TCC** to manage privacy permissions:
- Camera
- Microphone
- **Screen Recording** (used by LiquidGlassShot)
- Accessibility
- Files & Folders
- Contacts, Calendar, etc.

**TCC Database:**
- Location: `/Library/Application Support/com.apple.TCC/TCC.db` (system-wide)
- Location: `~/Library/Application Support/com.apple.TCC/TCC.db` (per-user)
- SQLite database
- Tracks which apps have which permissions

## How macOS Identifies Your App

### Three Key Identifiers

#### 1. Bundle Identifier (CFBundleIdentifier)

**From Info.plist:**
```xml
<key>CFBundleIdentifier</key>
<string>com.yourcompany.LiquidGlassShot</string>
```

**Used by TCC:** Primary identifier for permission tracking

**Important:** All builds of your app should use **same bundle ID**

#### 2. Bundle Path

**Physical location of .app bundle:**
```
/Users/you/Documents/projects/Screenshot/LiquidGlassShot.app
```

**Used by System Settings:** Display path to user

**Important:** System Settings shows **path where .app lives**

#### 3. Code Signature

**Embedded during code signing:**
```bash
codesign --sign - LiquidGlassShot.app
```

**Contains:**
- Team ID (blank for ad-hoc)
- Code requirements
- Entitlements

**Used by TCC:** Verify app hasn't been tampered with

## The System Settings UI

### Location

**System Settings → Privacy & Security → Screen & System Audio Recording**

**Shows:**
- List of apps that have requested Screen Recording permission
- Toggle switches (ON = granted, OFF = denied)
- App names and paths

### What You See

```
Screen & System Audio Recording
Allow the applications below to record the content of your screen and system audio, even while using other applications.

[✓] LiquidGlassShot
    /Users/you/Documents/projects/Screenshot/LiquidGlassShot.app

[ ] OBS Studio
    /Applications/OBS.app
```

### App Entry Fields

Each app entry shows:
- **Checkbox:** Permission granted (checked) or denied (unchecked)
- **App Name:** From `CFBundleDisplayName` in Info.plist
- **Path:** Physical location of .app bundle

## The Development Problem

### Multiple App Registrations

When developing, you might see:

```
[✓] LiquidGlassShot
    /Users/you/Documents/projects/Screenshot/LiquidGlassShot.app

[✓] LiquidGlassShot
    /Users/you/Library/Developer/Xcode/DerivedData/LiquidGlassShot-abc/Build/Products/Debug/LiquidGlassShot.app

[ ] LiquidGlassShot
    /Users/you/Downloads/LiquidGlassShot.app
```

**Why:** Each .app path is registered separately

**Problem:**
1. Confusing which app has permission
2. Which build are you actually running?
3. System Settings shows outdated paths

### How This Happens

**Timeline:**
1. Build with `build-app.sh` → Creates `LiquidGlassShot.app` at project root
2. Launch and grant permission → Registered in TCC
3. Later, run from Xcode → Creates new .app in DerivedData
4. Launch from Xcode and grant permission → **New registration**
5. Now have **two** entries in System Settings

**Result:** Confusion about which build is "blessed"

## Proper Setup for Development

### Goal

**One blessed build location** that System Settings knows about.

**Recommended:** Use `build-app.sh` output at project root

```
/Users/you/Documents/projects/Screenshot/LiquidGlassShot.app
```

**Why:**
- Stable path (doesn't change)
- Not cleaned by Xcode
- What users will actually run
- Matches release process

### Setup Steps

#### 1. Clean Everything

Remove all existing .app bundles:

```bash
# Remove project root .app
rm -rf LiquidGlassShot.app

# Remove Xcode DerivedData
rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*

# Clean Swift PM builds
swift package clean
```

#### 2. Remove from System Settings

**Option A: Manual Removal**
1. Open System Settings → Privacy & Security → Screen Recording
2. Find all LiquidGlassShot entries
3. Click each one
4. Click **[-]** button to remove
5. Repeat for all entries

**Option B: Reset TCC Database**
```bash
tccutil reset ScreenCapture
```

**⚠️ Warning:** Removes Screen Recording permission for **all apps**

**After reset:**
- All apps lose Screen Recording permission
- Must re-grant for OBS, QuickTime, etc.
- Use sparingly

#### 3. Build Fresh App

```bash
./build-app.sh
```

**Creates:** `LiquidGlassShot.app` at project root

**Verify:**
```bash
ls -ld LiquidGlassShot.app
```

#### 4. Launch and Grant Permission

```bash
open LiquidGlassShot.app
```

**macOS shows dialog:**
```
"LiquidGlassShot" would like to record this screen.

This app needs screen recording permission to capture screenshots.

[Deny]  [OK]
```

**Click OK**

#### 5. Verify Registration

**Open System Settings → Privacy & Security → Screen Recording**

**Should show:**
```
[✓] LiquidGlassShot
    /Users/you/Documents/projects/Screenshot/LiquidGlassShot.app
```

**Verify:**
- Only **one** entry for LiquidGlassShot
- Path points to project root (not DerivedData)
- Checkbox is **checked**

### Maintaining Clean State

#### During Development

**For code changes:**
- Use Xcode (`open Package.swift`, then Cmd+R)
- Fast iteration, no permission testing needed

**For permission testing:**
```bash
./build-app.sh  # Rebuilds at same path
open LiquidGlassShot.app  # Launches blessed build
```

**Key:** Always launch the same .app for permission testing

#### Don't Do This

❌ **Don't launch from Xcode for permission testing**
- Creates new .app in DerivedData
- Adds new System Settings entry
- Confusion ensues

❌ **Don't copy .app to different locations**
- Each location is tracked separately
- System Settings shows multiple entries

❌ **Don't change bundle ID between builds**
- TCC tracks by bundle ID
- Changing ID creates new permission entry

## Advanced TCC Management

### Viewing TCC Database

**Requires SIP disabled (not recommended)** or indirect methods

**Safer approach:** Use `tccutil` command

### tccutil Command

**Check permission status:**
```bash
# Unfortunately, tccutil doesn't have a "query" command
# Can only reset
```

**Reset specific service:**
```bash
tccutil reset ScreenCapture  # Screen Recording
tccutil reset Camera         # Camera
tccutil reset Microphone     # Microphone
tccutil reset All            # Everything (nuclear option)
```

**No output = success**

### When to Reset Permissions

**Use `tccutil reset ScreenCapture` when:**
- System Settings shows wrong/outdated app
- Multiple entries for same app
- Permission seems granted but doesn't work
- Fresh start needed

**Don't reset unnecessarily:**
- Disrupts all apps with Screen Recording permission
- Must re-grant for everything (OBS, QuickTime, etc.)

## Debugging Permission Issues

### Symptom: Permission Request Never Appears

**Possible causes:**

#### 1. App Not Code Signed

**Check:**
```bash
codesign -dvv LiquidGlassShot.app
```

**Should show:**
```
Signature=adhoc
...
```

**If not signed:**
```bash
./build-app.sh  # Signs automatically
```

#### 2. Missing Info.plist Key

**Check Info.plist:**
```bash
grep -A1 "NSScreenCaptureDescription" Sources/LiquidGlassShot/Info.plist
```

**Should show:**
```xml
<key>NSScreenCaptureDescription</key>
<string>This app needs screen recording permission to capture screenshots.</string>
```

**If missing:** Add to Info.plist and rebuild

#### 3. Permission Already Denied

**Check System Settings:**
- Privacy & Security → Screen Recording
- Look for LiquidGlassShot with **unchecked** box

**Solution:** Check the box manually

### Symptom: Permission Granted But Capture Fails

**Possible causes:**

#### 1. Wrong App Running

**Problem:** Different .app has permission, not the one running

**Check which app is running:**
```bash
ps aux | grep LiquidGlassShot
```

**Output shows path:**
```
/Users/you/.../LiquidGlassShot.app/Contents/MacOS/LiquidGlassShot
```

**Compare to System Settings:**
- If paths don't match, wrong app has permission

**Solution:**
1. Quit running app
2. Remove incorrect entry from System Settings
3. Launch correct app: `open LiquidGlassShot.app`

#### 2. Entitlements Not Embedded

**Check entitlements:**
```bash
codesign -d --entitlements - LiquidGlassShot.app
```

**Should show:**
```xml
<key>com.apple.security.app-sandbox</key>
<true/>
<key>com.apple.security.files.user-selected.read-write</key>
<true/>
```

**If missing:** Rebuild with `./build-app.sh`

### Symptom: Multiple Entries in System Settings

**Problem:** See 2+ LiquidGlassShot entries

**Why:** Launched from multiple locations

**Solution:**
```bash
# 1. Remove all entries from System Settings manually

# 2. Clean all builds
rm -rf LiquidGlassShot.app
rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*

# 3. Build fresh
./build-app.sh

# 4. Launch ONLY this .app
open LiquidGlassShot.app

# 5. Grant permission

# 6. Verify ONLY ONE entry in System Settings
```

## System Settings Quick Reference

### Opening System Settings

**Via UI:**
1. Click Apple menu → System Settings
2. Privacy & Security
3. Screen & System Audio Recording

**Via Terminal:**
```bash
open "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
```

**From App Code:**
```swift
let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!
NSWorkspace.shared.open(url)
```

### Granting Permission

**Method 1: When Prompted**
- App requests permission → Dialog appears → Click OK

**Method 2: Manually**
1. Open System Settings → Screen Recording
2. Find app in list
3. Toggle switch to ON

**Method 3: From Terminal** (macOS 10.15+)
```bash
# This triggers the permission dialog programmatically
CGRequestScreenCaptureAccess()
# Not directly available from terminal, must be in code
```

### Revoking Permission

**In System Settings:**
1. Privacy & Security → Screen Recording
2. Find app
3. Toggle switch to OFF

**Or remove app:**
1. Select app
2. Click **[-]** button
3. App removed from list (permission revoked)

### Re-granting Permission

**After revoking or removing:**
1. Launch app again
2. App requests permission again
3. Dialog appears again
4. Grant permission

**Or toggle ON in System Settings**

## Workflow Integration

### Recommended Development Flow

```mermaid
graph TD
    A[Code Changes] --> B{Need Permission Testing?}
    B -->|No| C[Use Xcode: Cmd+R]
    B -->|Yes| D[./build-app.sh]
    D --> E[open LiquidGlassShot.app]
    E --> F[Test Permissions]
    F --> G{Permission Works?}
    G -->|Yes| H[Continue Development]
    G -->|No| I[Check System Settings]
    I --> J{Correct .app has permission?}
    J -->|Yes| K[Debug code]
    J -->|No| L[Remove wrong entry]
    L --> D
```

### Checklist Before Testing Permissions

- [ ] Latest code changes saved
- [ ] Run `./build-app.sh`
- [ ] Quit any running LiquidGlassShot instances
- [ ] Launch with `open LiquidGlassShot.app` (project root)
- [ ] Verify System Settings shows project root path
- [ ] Test screen capture

### Clean State Checklist

For fresh start or debugging:

- [ ] Remove all LiquidGlassShot entries from System Settings
- [ ] Delete `LiquidGlassShot.app` from project root
- [ ] Delete DerivedData: `rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*`
- [ ] Run `./build-app.sh`
- [ ] Launch `open LiquidGlassShot.app`
- [ ] Grant permission when prompted
- [ ] Verify single entry in System Settings at correct path

## Summary

### Key Takeaways

1. **System Settings tracks apps by Bundle ID + Path**
2. **Different paths = different entries**
3. **Use `build-app.sh` for consistent path**
4. **Test permissions ONLY with project root .app**
5. **Clean up old entries regularly**

### The Golden Rule

> Always test Screen Recording permission with the same .app location:
> `/Users/[you]/Documents/projects/Screenshot/LiquidGlassShot.app`
>
> Built with: `./build-app.sh`

This ensures System Settings shows the correct app with the correct permissions.
