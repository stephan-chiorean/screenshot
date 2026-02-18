# Clean Start Workflow

Complete clean slate setup for LiquidGlassShot - use when everything is broken or onboarding new developers.

## When to Use This

- Everything is broken and you need to start completely fresh
- System Settings shows multiple outdated entries
- Permission issues persist after other fixes
- Onboarding a new developer to the project
- Dependency resolution is failing
- You ran from Xcode and System Settings shows wrong path

## Step 1: Clean All Builds

Remove all old builds and artifacts:

```bash
# Remove any previous .app bundles
rm -rf LiquidGlassShot.app
```

```bash
# Clean Xcode DerivedData
rm -rf ~/Library/Developer/Xcode/DerivedData/Screenshot-*
```

```bash
# Clean Swift PM build artifacts
swift package clean
```

```bash
# Remove .build directory
rm -rf .build
```

```bash
# Remove package resolution
rm Package.resolved
```

## Step 2: Reset Screen Recording Permissions

**⚠️ WARNING:** This resets Screen Recording permissions for ALL apps on your system (OBS, QuickTime, etc. will need re-authorization)

```bash
tccutil reset ScreenCapture
```

**Alternative (Manual):**
1. Open System Settings → Privacy & Security → Screen Recording
2. Remove any LiquidGlassShot entries (click `-` button)
3. Close System Settings

## Step 3: Resolve Dependencies

```bash
swift package resolve
```

## Step 4: Build Fresh App Bundle

```bash
./build-app.sh
```

**Expected output:** `LiquidGlassShot.app` created in project root

## Step 5: Launch and Grant Permission

```bash
open LiquidGlassShot.app
```

**What happens:**
1. App launches
2. macOS detects Screen Recording request
3. Shows permission dialog
4. Click "OK" or "Allow" to grant permission
5. System Settings now knows about this specific .app

## Step 6: Verify System Settings

1. Open System Settings → Privacy & Security → Screen Recording
2. Look for LiquidGlassShot entry
3. **Verify path shows:** `/Users/[you]/Documents/projects/Screenshot/LiquidGlassShot.app`
4. Ensure toggle is ON (green)

## Step 7: Test Screenshot Capture

1. Set a target folder in Settings (Cmd+,)
2. Press Cmd+Shift+6 (or click UI button)
3. Verify screenshot appears in target folder
4. Check HUD preview shows correctly

## Clean Start Checklist

Use this checklist to verify each step:

- [ ] Removed .app bundle: `rm -rf LiquidGlassShot.app`
- [ ] Cleaned DerivedData: `rm -rf ~/Library/Developer/Xcode/DerivedData/Screenshot-*`
- [ ] Cleaned SPM builds: `swift package clean`
- [ ] Removed .build: `rm -rf .build`
- [ ] Removed Package.resolved: `rm Package.resolved`
- [ ] Reset permissions: `tccutil reset ScreenCapture`
- [ ] Resolved dependencies: `swift package resolve`
- [ ] Built fresh: `./build-app.sh`
- [ ] Launched: `open LiquidGlassShot.app`
- [ ] Granted permission when prompted
- [ ] Verified in System Settings: Path is `[project]/LiquidGlassShot.app`
- [ ] Verified toggle is ON (green)
- [ ] Set target folder in Settings
- [ ] Tested screenshot: Cmd+Shift+6
- [ ] Verified screenshot saved to target folder

## One-Liner (Copy-Paste)

For quick clean start after initial setup:

```bash
rm -rf LiquidGlassShot.app && rm -rf ~/Library/Developer/Xcode/DerivedData/Screenshot-* && swift package clean && rm -rf .build && rm Package.resolved && tccutil reset ScreenCapture && swift package resolve && ./build-app.sh && open LiquidGlassShot.app
```

**Note:** You'll still need to manually grant permission when prompted.

## Post-Cleanup Rebuild Flow

If you've already done cleanup and just need to rebuild:

```bash
# Build
./build-app.sh

# Launch
open LiquidGlassShot.app

# Grant permission when prompted
# Verify in System Settings
# Test with Cmd+Shift+6
```

## Troubleshooting

### Permission Dialog Doesn't Appear

**Problem:** App launches but no permission prompt

**Solution:**
1. App might already have permission (check System Settings)
2. Or permission was previously denied
3. Reset with `tccutil reset ScreenCapture` and try again

### System Settings Shows Wrong Path

**Problem:** Path shows DerivedData instead of project root

**Solution:**
1. Remove entry from System Settings
2. Make sure you're launching `./LiquidGlassShot.app` (project root)
3. NOT the one in `~/Library/Developer/Xcode/DerivedData/`

### App Won't Launch

**Problem:** `open LiquidGlassShot.app` fails

**Solution:**
1. Check if build succeeded: `ls -la LiquidGlassShot.app`
2. Verify code signature: `codesign -dvv LiquidGlassShot.app`
3. Rebuild: `./build-app.sh`

## Next Steps

After clean start is complete:
- See [development-workflow.md](../development-workflow.md) for day-to-day development
- See [system-settings-setup.md](../system-settings-setup.md) for understanding permissions
