# Development Workflow & System Settings Setup

## The Problem: Why System Settings Shows Old Builds

macOS System Settings (Privacy & Security → Screen Recording) identifies apps by:
1. **Bundle Identifier** (from Info.plist)
2. **Bundle Path** (where the .app is located)
3. **Code Signature** (embedded in the .app)

When you run from Xcode vs. `build-app.sh`, macOS may see these as **different apps** because:
- Different bundle paths
- Different signatures
- Potentially different bundle IDs

**Result:** System Settings shows multiple entries or outdated versions of your app.

## Quick Fix: Copy-Paste Commands

### Full Clean Slate (Nuclear Option)

**When to use:**
- Everything is broken and you need to start completely fresh
- System Settings shows multiple outdated entries
- Permission issues persist after other fixes
- Onboarding a new developer to the project
- Dependency resolution is failing

**⚠️ Warning:** This resets Screen Recording permissions for ALL apps on your system (OBS, QuickTime, etc. will need re-authorization)

**Remove all app bundles:**
```bash
rm -rf LiquidGlassShot.app
```

**Clean Xcode DerivedData:**
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*
```

**Clean Swift PM build artifacts:**
```bash
swift package clean
```

```bash
rm -rf .build
```

**Remove package resolution:**
```bash
rm Package.resolved
```

**Reset Screen Recording permissions (⚠️ WARNING: affects ALL apps):**
```bash
tccutil reset ScreenCapture
```

**Resolve dependencies:**
```bash
swift package resolve
```

**Build fresh app bundle:**
```bash
./build-app.sh
```

**Launch and grant permission:**
```bash
open LiquidGlassShot.app
```

---

### Quick Clean (Most Common)

**When to use:**
- System Settings shows wrong app path (DerivedData instead of project root)
- After pulling latest code changes
- Before testing permissions/screen recording
- Regular development workflow cleanup
- You ran from Xcode and need to fix System Settings

**This is the recommended approach for most situations.**

```bash
rm -rf LiquidGlassShot.app
```

```bash
rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*
```

```bash
swift package clean
```

```bash
./build-app.sh
```

```bash
open LiquidGlassShot.app
```

---

### Minimal Clean (Just the App)

**When to use:**
- You only made code changes (no dependency updates)
- System Settings is already showing correct path
- Just need to rebuild and test quickly
- During active development iteration

```bash
rm -rf LiquidGlassShot.app
```

```bash
./build-app.sh
```

```bash
open LiquidGlassShot.app
```

---

### One-Liner for Daily Use

**When to use:**
- Quick rebuild after code changes
- Your go-to command for testing
- Want to see changes immediately
- Already have permissions granted

**Perfect for:** Adding to your shell history for quick access (↑ arrow)

```bash
rm -rf LiquidGlassShot.app && ./build-app.sh && open LiquidGlassShot.app
```

---

**After running any of these:**
1. Grant Screen Recording permission when prompted
2. Verify in System Settings → Privacy & Security → Screen Recording
3. Check path shows: `/Users/[you]/Documents/projects/Screenshot/LiquidGlassShot.app`

---

## Understanding the Build Methods

### Method 1: Running from Xcode (Cmd+R)

**What happens:**
```
Xcode builds → Creates .app in DerivedData → Launches app
```

**Location:**
```
~/Library/Developer/Xcode/DerivedData/LiquidGlassShot-[hash]/Build/Products/Debug/LiquidGlassShot.app
```

**Properties:**
- Xcode-managed signing
- Debug configuration
- Bundle ID from Xcode project settings
- **System Settings registers this path**

**Pros:**
- ✅ Fast iteration
- ✅ Full Xcode debugging
- ✅ Breakpoints work
- ✅ Automatic rebuild

**Cons:**
- ⚠️ Different path each time (DerivedData can be cleaned)
- ⚠️ Not the "real" app bundle
- ⚠️ System Settings shows DerivedData path

### Method 2: build-app.sh Script

**What happens:**
```
Script builds → Creates .app in project root → Manually launch
```

**Location:**
```
/Users/stephanchiorean/Documents/projects/Screenshot/LiquidGlassShot.app
```

**Properties:**
- Ad-hoc signing (local only)
- Release configuration
- Bundle ID from Info.plist
- **System Settings registers this path**

**Pros:**
- ✅ Proper app bundle structure
- ✅ Stable path (doesn't change)
- ✅ What users will actually run
- ✅ Release optimizations

**Cons:**
- ⚠️ No debugging
- ⚠️ Manual rebuild required
- ⚠️ Slower iteration

### Method 3: Swift Run (Command Line)

**What happens:**
```
swift run → Builds bare executable → Runs directly
```

**Location:**
```
.build/debug/LiquidGlassShot (not a .app bundle)
```

**Properties:**
- No app bundle
- No permissions support
- **Cannot request Screen Recording permission**

**Only use for:** Quick syntax checks, non-permission testing

## The System Settings Recognition Problem

### Scenario

You have:
1. **Old build** at some path (maybe old `build-app.sh` output or DerivedData)
2. **New build** from Xcode at DerivedData path
3. System Settings shows **old build**

### Why This Happens

macOS TCC (Transparency, Consent, and Control) database tracks apps by:
- Bundle ID + Bundle Path combination
- First app at a given path "wins"
- Doesn't automatically detect app updates

**Result:** System Settings shows the first version it saw, not the latest.

## Complete Setup Flow

### Initial Setup (First Time)

#### Step 1: Clean Slate

Remove all old builds:

```bash
# Remove any previous .app bundles
rm -rf LiquidGlassShot.app

# Clean Xcode DerivedData
rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*

# Clean Swift PM build artifacts
swift package clean
```

#### Step 2: Reset System Settings Permissions

**Option A: Reset TCC database (requires restart)**
```bash
# Reset Screen Recording permissions for all apps
tccutil reset ScreenCapture
```

**Option B: Manual removal**
1. Open System Settings → Privacy & Security → Screen Recording
2. Remove LiquidGlassShot entries (click `-` button)
3. Close System Settings

#### Step 3: Build Proper App Bundle

```bash
# Build and create .app bundle
./build-app.sh
```

**Output:** `LiquidGlassShot.app` in project root

#### Step 4: Launch and Grant Permission

```bash
# Launch the app
open LiquidGlassShot.app
```

**What happens:**
1. App launches
2. macOS detects Screen Recording request
3. Shows permission dialog
4. Grant permission
5. **System Settings now knows about this specific .app**

#### Step 5: Verify System Settings

1. Open System Settings → Privacy & Security → Screen Recording
2. Look for LiquidGlassShot entry
3. **Verify path shows:** `/Users/.../Screenshot/LiquidGlassShot.app`
4. Ensure toggle is ON (green)

### Development Workflow (Day-to-Day)

#### For Code Changes That Don't Need Permissions Testing

**Use Xcode:**
```bash
open Package.swift
# Press Cmd+R to run
# Make changes, Cmd+R again
```

**Fast iteration, no permission issues to worry about**

#### For Testing Screen Recording / Permissions

**Rebuild the bundle:**
```bash
# 1. Make your code changes
# 2. Rebuild app bundle
./build-app.sh

# 3. Launch
open LiquidGlassShot.app
```

**Note:** Because the path is stable (`LiquidGlassShot.app` in project root), System Settings continues to recognize this as the same app.

#### Hybrid Approach (Recommended)

**Daily development:**
1. Use Xcode for rapid iteration (Cmd+R)
2. Test UI, logic, non-permission features

**Before commits/testing:**
1. Run `./build-app.sh`
2. Test with `open LiquidGlassShot.app`
3. Verify permissions work
4. Test complete user flow

## Configuring Xcode to Build Proper Bundle

### Option: Xcode Scheme Build Settings

If you want Xcode to always build to a stable location:

#### Step 1: Open Scheme Settings

1. `open Package.swift` (opens in Xcode)
2. Product → Scheme → Edit Scheme...
3. Select "Run" on left
4. Go to "Info" tab

#### Step 2: Set Custom Build Location

**Advanced: Custom Build Location**

This is complex with SPM. Instead, use a **post-build script**.

#### Step 3: Add Run Script Phase (If using Xcode Project)

**Note:** Swift Package Manager doesn't support build phases directly. You'd need to convert to .xcodeproj.

**Alternative:** Keep using `build-app.sh` for final builds.

## Troubleshooting

### System Settings Shows Wrong App

**Problem:** System Settings shows old build or wrong path

**Solution:**
```bash
# 1. Remove app from System Settings manually
#    (Privacy & Security → Screen Recording → remove LiquidGlassShot)

# 2. OR reset TCC database
tccutil reset ScreenCapture

# 3. Clean all builds
rm -rf LiquidGlassShot.app
rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*
swift package clean

# 4. Rebuild
./build-app.sh

# 5. Launch and re-grant permission
open LiquidGlassShot.app
```

### Multiple LiquidGlassShot Entries in System Settings

**Problem:** See multiple entries (DerivedData, project root, etc.)

**Solution:**
```bash
# 1. Remove all entries manually in System Settings

# 2. Decide which build method to use:
#    - Development: Xcode (fast, but DerivedData path)
#    - Testing/Production: build-app.sh (stable path)

# 3. Stick with ONE method for permission testing
#    Use build-app.sh for anything involving permissions
```

### Permission Denied Even After Granting

**Problem:** App can't capture screen despite permission showing as granted

**Causes:**
1. System Settings shows different app than the one running
2. App not properly code signed
3. Entitlements not embedded

**Solution:**
```bash
# 1. Verify which app is actually running
ps aux | grep LiquidGlassShot
# Check the path shown

# 2. Verify signature and entitlements
codesign -dvv LiquidGlassShot.app
codesign -d --entitlements - LiquidGlassShot.app

# 3. If signature missing or wrong, rebuild
./build-app.sh

# 4. Quit app completely
killall LiquidGlassShot

# 5. Launch the correct .app
open LiquidGlassShot.app  # The one in project root
```

### Can't Remove Old Entry from System Settings

**Problem:** Remove button grayed out or entry keeps coming back

**Solution:**
```bash
# Nuclear option: Reset TCC database
tccutil reset ScreenCapture

# This removes ALL screen recording permissions
# You'll need to re-grant for all apps
```

## Best Practices

### ✅ Do This

1. **Use build-app.sh for permission testing**
   - Stable path
   - Proper signing
   - System Settings recognizes consistently

2. **Clean before important testing**
   ```bash
   ./build-app.sh && open LiquidGlassShot.app
   ```

3. **Keep one "blessed" .app location**
   - Use project root: `LiquidGlassShot.app`
   - Don't move it around
   - System Settings remembers this path

4. **Document your workflow**
   - In README.md or CONTRIBUTING.md
   - Tell contributors to use build-app.sh for permission testing

### ❌ Avoid This

1. **Don't test permissions from Xcode builds**
   - DerivedData path changes
   - Creates confusion in System Settings

2. **Don't run multiple versions simultaneously**
   - Confuses which app has permission
   - Hard to debug which build is active

3. **Don't manually copy .app around**
   - System Settings tracks by path
   - Moving .app breaks permission link

## Xcode vs build-app.sh Decision Matrix

| Task | Use Xcode | Use build-app.sh |
|------|-----------|------------------|
| Quick code changes | ✅ Yes | ❌ No (too slow) |
| UI layout tweaking | ✅ Yes | ❌ No |
| Debugging crashes | ✅ Yes | ❌ No (no debugger) |
| Testing hotkeys | ✅ Yes | ✅ Yes |
| **Testing Screen Recording** | ❌ No (wrong path) | ✅ **Yes** |
| **Testing permissions** | ❌ No | ✅ **Yes** |
| Pre-commit testing | ❌ No | ✅ Yes |
| Release builds | ❌ No | ✅ Yes |
| Showing to users | ❌ No | ✅ Yes |

## Advanced: Automated Build on Save

### Option 1: Xcode Build on Save

Xcode automatically rebuilds when you Cmd+R. Use this for rapid iteration.

### Option 2: Watch Script for build-app.sh

Create a file watcher that rebuilds on changes:

```bash
#!/bin/bash
# watch-build.sh

fswatch -o Sources/ | while read change; do
    echo "Detected change, rebuilding..."
    ./build-app.sh
done
```

**Install fswatch:**
```bash
brew install fswatch
```

**Run:**
```bash
./watch-build.sh &
```

**Now:** Every save triggers `./build-app.sh`

## Clean Start Checklist

Use this when onboarding new developers or starting fresh:

- [ ] Clean all builds: `rm -rf LiquidGlassShot.app`
- [ ] Clean DerivedData: `rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*`
- [ ] Clean SPM builds: `swift package clean`
- [ ] Reset permissions: Remove from System Settings or `tccutil reset ScreenCapture`
- [ ] Build fresh: `./build-app.sh`
- [ ] Launch: `open LiquidGlassShot.app`
- [ ] Grant permission when prompted
- [ ] Verify in System Settings: Check path is `[project]/LiquidGlassShot.app`
- [ ] Test screenshot capture: Press Cmd+Shift+6
- [ ] Verify screenshot saved to target folder

## Summary

**The Golden Rule:**

> **Always test permissions with `./build-app.sh` + `open LiquidGlassShot.app`**
>
> Use Xcode for everything else, but when you need to test Screen Recording or final behavior, rebuild the bundle.

This ensures System Settings always sees a consistent, properly-signed app at a stable path.
