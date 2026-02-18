# Setup Documentation

Complete setup and development workflow guides for LiquidGlassShot.

## Quick Start

**First time setup:**
```bash
# 1. Build the app
./build-app.sh

# 2. Launch and grant permission
open LiquidGlassShot.app

# 3. Select target folder in UI
# 4. Test capture with Cmd+Shift+6
```

**For development:**
```bash
# Fast iteration (no permissions)
open Package.swift  # Then Cmd+R in Xcode

# Testing permissions
./build-app.sh && open LiquidGlassShot.app
```

## Documentation Files

### [first-time-setup.md](./first-time-setup.md)
Complete initial setup from scratch
- Prerequisites (Xcode, macOS version)
- Cloning repository
- First build
- Granting permissions
- Verification checklist
- Troubleshooting common issues

**Use when:**
- Setting up project for first time
- Onboarding new developers
- Clean reinstall needed

### [development-workflow.md](./development-workflow.md)
Day-to-day development and System Settings management
- Understanding Xcode vs build-app.sh
- Why System Settings shows old builds
- Proper development workflow
- When to use which build method
- Debugging permission issues

**Use when:**
- Daily development work
- System Settings shows wrong app
- Multiple app entries appearing
- Testing permissions

### [system-settings-setup.md](./system-settings-setup.md)
Deep dive into macOS TCC database and permissions
- How macOS identifies apps
- TCC (Transparency, Consent, and Control) system
- Managing System Settings entries
- Debugging permission problems
- Advanced tccutil usage

**Use when:**
- Understanding permission system
- Debugging complex permission issues
- Need to reset TCC database
- Learning macOS security model

## Common Workflows

### Clean Build for Permission Testing

```bash
# Clean everything
rm -rf LiquidGlassShot.app
rm -rf ~/Library/Developer/Xcode/DerivedData/LiquidGlassShot*
swift package clean

# Build fresh
./build-app.sh

# Launch
open LiquidGlassShot.app
```

### Reset System Settings Permissions

```bash
# Option 1: Manual removal in System Settings UI
# Go to: Privacy & Security → Screen Recording
# Remove LiquidGlassShot entries

# Option 2: Reset via terminal (removes ALL screen recording permissions)
tccutil reset ScreenCapture

# Then rebuild and relaunch
./build-app.sh
open LiquidGlassShot.app
```

### Verify App Setup

```bash
# Check app bundle exists
ls -la LiquidGlassShot.app

# Check code signature
codesign -dvv LiquidGlassShot.app

# Check entitlements
codesign -d --entitlements - LiquidGlassShot.app

# Check bundle structure
ls -R LiquidGlassShot.app/Contents
```

## Quick Reference Commands

### Building

```bash
# Build release with proper bundle
./build-app.sh

# Build debug from command line
swift build

# Build and run from command line (no .app bundle)
swift run

# Clean build artifacts
swift package clean
```

### Launching

```bash
# Launch .app bundle (correct way for permissions)
open LiquidGlassShot.app

# Run from Xcode
open Package.swift  # Then Cmd+R

# Check what's running
ps aux | grep LiquidGlassShot
```

### System Settings

```bash
# Open Screen Recording settings directly
open "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"

# Reset Screen Recording permissions (all apps)
tccutil reset ScreenCapture

# Reset all TCC permissions (nuclear option)
tccutil reset All
```

### Debugging

```bash
# Check app signature
codesign -dvv LiquidGlassShot.app

# Check entitlements
codesign -d --entitlements - LiquidGlassShot.app

# Verify Info.plist copied correctly
cat LiquidGlassShot.app/Contents/Info.plist

# Check for permission description
grep -A1 "NSScreenCaptureDescription" LiquidGlassShot.app/Contents/Info.plist

# View app logs in Console.app
# Open Console.app and filter for "LiquidGlassShot"
```

## Troubleshooting Decision Tree

```
Problem: Screenshot capture not working
    │
    ├─> Permission granted in System Settings?
    │   ├─> No → Grant permission manually
    │   └─> Yes → Continue
    │
    ├─> Correct .app path in System Settings?
    │   ├─> No → Remove entry, rebuild, relaunch
    │   └─> Yes → Continue
    │
    ├─> App properly signed?
    │   ├─> No → Run ./build-app.sh
    │   └─> Yes → Continue
    │
    └─> Check code/logs for errors
```

## Decision Matrix: Xcode vs build-app.sh

| When to use... | Xcode (Cmd+R) | build-app.sh |
|----------------|---------------|--------------|
| Editing code | ✅ | ❌ |
| Quick testing | ✅ | ❌ |
| Debugging | ✅ | ❌ |
| Testing Screen Recording | ❌ | ✅ |
| Testing permissions | ❌ | ✅ |
| Pre-commit testing | ❌ | ✅ |
| Demo to others | ❌ | ✅ |

## File Locations Reference

### Project Files
```
/Users/[you]/Documents/projects/Screenshot/
├── LiquidGlassShot.app          # Built .app bundle (build-app.sh)
├── Package.swift                 # SPM manifest
├── build-app.sh                  # Build script
├── LiquidGlassShot.entitlements # Permissions
└── Sources/
    └── LiquidGlassShot/
        ├── Info.plist            # App metadata
        └── *.swift               # Source files
```

### Xcode Build Location
```
~/Library/Developer/Xcode/DerivedData/
└── LiquidGlassShot-[hash]/
    └── Build/Products/Debug/
        └── LiquidGlassShot.app   # Xcode .app (Cmd+R)
```

### Swift PM Build Location
```
.build/
├── debug/
│   └── LiquidGlassShot          # Debug executable (swift build)
└── release/
    └── LiquidGlassShot          # Release executable (swift build -c release)
```

### System Settings Storage
```
# TCC Database (don't edit directly!)
~/Library/Application Support/com.apple.TCC/TCC.db

# User preferences (bundle settings)
~/Library/Preferences/com.yourcompany.LiquidGlassShot.plist
```

## Environment Variables

None required for basic building.

**Optional:** Set custom bundle ID
```bash
# Would require modifying Info.plist
# Not recommended - use default bundle ID
```

## Dependencies

### Required
- **Xcode:** 15.0+ (for Swift 5.9+)
- **macOS:** 13.0+ (14.0+ recommended)
- **Git:** Usually pre-installed

### Swift Packages (auto-resolved)
- **KeyboardShortcuts:** 1.14.0+ (from GitHub)

### Optional
- **fswatch:** For auto-rebuild on file changes
  ```bash
  brew install fswatch
  ```

## Best Practices

### ✅ Do This
1. Use `./build-app.sh` for permission testing
2. Keep one blessed .app location (project root)
3. Clean old entries from System Settings regularly
4. Verify signature and entitlements after building
5. Test with real .app bundle, not `swift run`

### ❌ Don't Do This
1. Don't test permissions from Xcode builds
2. Don't copy .app to multiple locations
3. Don't change bundle ID between builds
4. Don't run multiple versions simultaneously
5. Don't edit TCC database directly

## Getting Help

### Check Logs
```bash
# View in Console.app
# Filter for: "LiquidGlassShot" or "ScreenCapture"

# Or terminal logs
log stream --predicate 'process == "LiquidGlassShot"' --level debug
```

### Common Issues Links
- [System Settings shows wrong app](./development-workflow.md#the-system-settings-recognition-problem)
- [Permission request never appears](./system-settings-setup.md#symptom-permission-request-never-appears)
- [Multiple app entries](./system-settings-setup.md#symptom-multiple-entries-in-system-settings)
- [Build failures](./first-time-setup.md#troubleshooting)

### Documentation Structure
```
.bluekit/project/
├── setup/                    # ← You are here
│   ├── README.md             # This file (overview)
│   ├── first-time-setup.md   # Initial setup
│   ├── development-workflow.md # Daily workflow
│   └── system-settings-setup.md # Permissions deep dive
├── architecture/             # High-level design
├── core/                     # Component documentation
├── ui/                       # UI documentation
├── configuration/            # Build config
└── build/                    # Build process
```

## Next Steps After Setup

1. Read through [development-workflow.md](./development-workflow.md)
2. Make a test change and rebuild with `./build-app.sh`
3. Explore architecture docs in `../architecture/`
4. Review component docs in `../core/` and `../ui/`
5. Start contributing!

## Summary

**The essentials:**
- First time: Read [first-time-setup.md](./first-time-setup.md)
- Development: Read [development-workflow.md](./development-workflow.md)
- Permissions issues: Read [system-settings-setup.md](./system-settings-setup.md)

**The golden rule:**
> Always test Screen Recording permission with `./build-app.sh` + `open LiquidGlassShot.app`
