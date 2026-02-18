---
id: getting-started-with-liquidglassshot
alias: Getting Started with LiquidGlassShot
type: walkthrough
is_base: false
version: 1
tags:
  - onboarding
  - macos
  - screenshot
description: Beginner-friendly introduction to LiquidGlassShot for new contributors covering what it is, how it works, and how to start developing
complexity: simple
format: documentation
---
# Getting Started with LiquidGlassShot

Welcome! This guide will help you understand what LiquidGlassShot is and how to start contributing.

## What is LiquidGlassShot?

LiquidGlassShot is a macOS screenshot utility that makes it easy to capture screenshots and save them directly to a project folder of your choice.

**Key features:**
- Global keyboard shortcut (Cmd+Shift+6) to capture screenshots
- Saves directly to your chosen project folder
- Shows a "liquid glass" style preview HUD
- Runs in the background, always ready

## How It Works

### The Basic Flow

1. **You set a target folder** using the Settings window (Cmd+,)
2. **You press Cmd+Shift+6** (or click the capture button)
3. **LiquidGlassShot captures your screen** using macOS ScreenCaptureKit
4. **Saves the PNG** to your target folder with a timestamp filename
5. **Shows a preview HUD** with the captured image

### Why This is Useful

Instead of:
- Taking a screenshot with macOS (Cmd+Shift+4)
- Finding it on your Desktop
- Moving it to your project folder
- Renaming it

You just:
- Press Cmd+Shift+6
- Done! It's already in your project folder

## The Code Structure

The app is organized into a few key areas:

### Core Components

```
Sources/LiquidGlassShot/
├── LiquidGlassShotApp.swift       # App entry point
├── ContentView.swift               # Main UI window
├── SettingsView.swift              # Settings window
├── Hotkey.swift                    # Keyboard shortcut definition
├── Core/
│   ├── ScreenshotCoordinator.swift  # Orchestrates capture flow
│   ├── ScreenCaptureService.swift   # Handles screen capture
│   ├── ProjectPathStore.swift       # Manages target folder
│   └── ImageEncoding.swift          # PNG encoding
└── HUD/
    ├── HUDView.swift                # Preview UI
    └── HUDWindowController.swift    # HUD window management
```

### What Each Component Does

#### **ScreenshotCoordinator**
The "brain" of the app. Coordinates the capture process:
- Checks if target folder is set
- Triggers screen capture
- Saves the file
- Shows the HUD preview

#### **ScreenCaptureService**
Uses macOS ScreenCaptureKit to actually capture the screen:
- Checks for Screen Recording permission
- Captures the main display
- Returns a CGImage (the screenshot)

#### **ProjectPathStore**
Manages the target folder selection:
- Stores the folder path using security-scoped bookmarks
- Persists across app launches
- Handles file access permissions

#### **HUD Components**
The floating "liquid glass" preview window:
- Shows the captured screenshot
- Displays save status
- Auto-dismisses after a few seconds

## The Permission System

### Why Permissions Matter

To capture your screen, LiquidGlassShot needs **Screen Recording permission**. This is a macOS security feature.

**The Challenge:**
macOS tracks permissions by app identity. If the app's identity changes, you lose the permission and have to grant it again.

**The Solution:**
We use an **Apple Development certificate** to sign the app. This gives it a stable identity, so you only need to grant permission once.

### What You'll See

First time running:
1. macOS shows a permission dialog: "LiquidGlassShot would like to record your screen"
2. Click "Allow"
3. Check System Settings → Privacy & Security → Screen Recording
4. LiquidGlassShot should be listed and turned ON

After that, you're good to go!

## Building and Running

### Prerequisites

- macOS 13+ (macOS 14+ recommended)
- Xcode installed
- Swift toolchain

### Quick Start

1. **Clone the repository**
   ```bash
   cd /path/to/Screenshot
   ```

2. **Build the app**
   ```bash
   ./build-app.sh
   ```

3. **Launch it**
   ```bash
   open LiquidGlassShot.app
   ```

4. **Grant Screen Recording permission** when prompted

5. **Set a target folder**
   - Click the app icon in menu bar (or window)
   - Press Cmd+, for Settings
   - Click "Choose Folder"
   - Select where you want screenshots saved

6. **Test it**
   - Press Cmd+Shift+6
   - Screenshot should appear in your target folder!

### Why Use build-app.sh?

The `build-app.sh` script:
- Compiles the Swift code
- Creates a proper `.app` bundle
- Signs it with your Apple Development certificate
- Makes it ready to run

**Alternative:** You can also open `Package.swift` in Xcode and press Cmd+R, but for testing permissions, use `build-app.sh`.

## Development Workflow

### Making Code Changes

1. **Edit the Swift files** in `Sources/LiquidGlassShot/`

2. **Rebuild the app**
   ```bash
   ./build-app.sh
   ```

3. **Launch and test**
   ```bash
   open LiquidGlassShot.app
   ```

4. **Try your changes** by pressing Cmd+Shift+6

### Using Xcode for Development

For faster iteration during UI work:

1. **Open in Xcode**
   ```bash
   open Package.swift
   ```

2. **Press Cmd+R** to build and run

3. **Make changes** and press Cmd+R again

4. **For final testing**, use `build-app.sh` to create the properly-signed bundle

### The Clean Rebuild Flow

If things feel broken or permissions are wonky:

```bash
# Remove old app
rm -rf LiquidGlassShot.app

# Clean DerivedData (Xcode cache)
rm -rf ~/Library/Developer/Xcode/DerivedData/Screenshot-*

# Rebuild from scratch
./build-app.sh

# Launch
open LiquidGlassShot.app
```

See `.bluekit/project/setup/workflows/clean-start.md` for the full nuclear option.

## Common Tasks

### Change the Keyboard Shortcut

**File:** `Sources/LiquidGlassShot/Hotkey.swift`

```swift
extension KeyboardShortcuts.Name {
    static let captureScreenshot = Self("captureScreenshot", default: .init(.six, modifiers: [.command, .shift]))
    //                                                                          ^^^^
    //                                                                          Change this!
}
```

Options: `.one`, `.two`, `.a`, `.space`, etc.

Rebuild and users can customize it further in Settings.

### Change Screenshot Filename Format

**File:** `Sources/LiquidGlassShot/Core/ScreenshotCoordinator.swift`

Line 40:
```swift
let filename = "Screenshot \(Date().formatted(date: .numeric, time: .standard)).png"
```

Change the format to whatever you want:
```swift
let filename = "capture-\(Date().timeIntervalSince1970).png"  // Unix timestamp
let filename = "shot-\(UUID().uuidString).png"                // UUID
```

### Add Custom HUD Messages

**File:** `Sources/LiquidGlassShot/Core/ScreenshotCoordinator.swift`

Line 47:
```swift
let hud = HUDWindowController(image: image, status: "Saved to \(url.lastPathComponent)")
```

Change the status message:
```swift
let hud = HUDWindowController(image: image, status: "✨ Screenshot saved!")
```

### Customize HUD Appearance

**File:** `Sources/LiquidGlassShot/HUD/HUDView.swift`

This SwiftUI view controls the preview window appearance. You can modify:
- Colors
- Size
- Border styles
- Animation timing

## Project Configuration

### Key Files

#### **Package.swift**
Swift Package Manager configuration:
- Defines dependencies (KeyboardShortcuts package)
- Sets minimum macOS version
- Declares the executable target

#### **Info.plist**
App metadata:
- Bundle name: "LiquidGlassShot"
- Bundle identifier: "com.liquidglassshot.app"
- Permission descriptions (Screen Recording)

#### **LiquidGlassShot.entitlements**
Security entitlements:
- App Sandbox enabled
- User-selected file access (for saving to folders)

#### **build-app.sh**
Build script that:
- Compiles the code
- Creates the .app bundle
- Signs with Apple Development certificate
- Makes it ready to run

## Understanding Permissions

### Why Does the App Need Screen Recording Permission?

To capture screenshots, the app uses **ScreenCaptureKit**, which requires Screen Recording permission (same as screen recording apps like OBS).

### Why Does Permission Sometimes Break?

**Short answer:** If the app's signature changes, macOS treats it as a different app and forgets the permission.

**Solution:** We use an Apple Development certificate (not ad-hoc signing) so the signature stays consistent across rebuilds.

**Longer explanation:** See `.bluekit/walkthroughs/macos-code-signing-and-permissions.md`

### Verifying Your App is Properly Signed

```bash
codesign -dvvv LiquidGlassShot.app 2>&1 | grep -E "Authority|TeamIdentifier"
```

**Good (stable signature):**
```
Authority=Apple Development: your.email@example.com
TeamIdentifier=XXXXXXXXXX
```

**Bad (unstable signature):**
```
Signature=adhoc
TeamIdentifier=not set
```

If you see "adhoc", the app will lose permissions on every rebuild. Make sure `build-app.sh` is signing with your Apple Development certificate.

## Troubleshooting

### "I don't see LiquidGlassShot in System Settings"

After launching the app, check:
- System Settings → Privacy & Security → Screen Recording
- Look for "LiquidGlassShot"
- Toggle it ON if it's off

If it's not there:
- macOS might not have prompted for permission yet
- Try triggering a capture (Cmd+Shift+6)
- Or quit and relaunch the app

### "Keyboard shortcut doesn't work"

1. **Check permission**: System Settings → Screen Recording → LiquidGlassShot should be ON
2. **Quit the app completely**: Cmd+Q or `killall LiquidGlassShot`
3. **Relaunch**: `open LiquidGlassShot.app`
4. **Try again**: Cmd+Shift+6

### "Permission keeps asking every time I rebuild"

This means the app signature is unstable (ad-hoc signing).

**Fix:**
1. Check you have an Apple Development certificate:
   ```bash
   security find-identity -v -p codesigning
   ```

2. Update `build-app.sh` to use your certificate (already done if you followed setup)

3. Rebuild:
   ```bash
   rm -rf LiquidGlassShot.app && ./build-app.sh
   ```

### "Screenshot isn't saving"

1. **Check target folder is set**: Open Settings (Cmd+,), verify a folder is selected
2. **Check permissions**: The folder should be user-selected (via NSOpenPanel)
3. **Check logs**: Look at console output when you trigger capture

### "Build fails"

Clean everything:
```bash
rm -rf LiquidGlassShot.app
rm -rf ~/Library/Developer/Xcode/DerivedData/Screenshot-*
swift package clean
./build-app.sh
```

## Next Steps

### Learn More

- **Deep dive on permissions**: `.bluekit/walkthroughs/macos-code-signing-and-permissions.md`
- **Clean start workflow**: `.bluekit/project/setup/workflows/clean-start.md`
- **Development workflow**: `.bluekit/project/setup/development-workflow.md`
- **Architecture overview**: `.bluekit/project/architecture/overview.md`

### Make Your First Change

Try one of these beginner-friendly tasks:

1. **Change the keyboard shortcut** to Cmd+Shift+5
2. **Customize the filename format** to use a different date format
3. **Add a menu bar icon** with status
4. **Change the HUD colors** to match your style

### Contributing

When you make changes:
1. Test with `./build-app.sh`
2. Verify screenshots still save correctly
3. Commit your changes
4. Share what you built!

## Summary

**What you learned:**
- LiquidGlassShot captures screenshots to a project folder
- Uses ScreenCaptureKit and requires Screen Recording permission
- Built with SwiftUI and Swift Package Manager
- Uses proper code signing for stable permissions
- `build-app.sh` creates the production-ready app

**What you can do:**
- Build and run the app
- Make code changes and test them
- Understand why permissions work the way they do
- Troubleshoot common issues

Welcome to the project! 🎉
