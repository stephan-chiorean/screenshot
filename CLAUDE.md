# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

LiquidGlassShot is a macOS screenshot utility that captures screenshots and saves them directly to a user-selected project folder. Built with SwiftUI and ScreenCaptureKit, it provides global keyboard shortcuts and a "liquid glass" HUD preview.

## Bluekit flow

use .bluekit/project to basically outline the structure of the app in the form of .mds and folders that describe the entire dna of the app. if it's empty, create it up to this point of the project. then add to it when necessary. .bluekit/project should always be up to date

## Development Commands

### Building and Running

**Run in Xcode (Recommended for development):**

```bash
# Open the package in Xcode
open Package.swift
# Then press Cmd+R to build and run
```

**Build from command line:**

```bash
# Debug build
swift build

# Release build
swift build -c release
```

**Create standalone .app bundle:**

```bash
# Builds, packages, and code-signs the app
./build-app.sh

# Then run the app
open LiquidGlassShot.app
```

### Testing

This project currently has no automated tests. Manual testing involves:

1. Setting a target folder in Settings (Cmd+,)
2. Triggering capture via global shortcut (default: Cmd+Shift+6) or UI button
3. Verifying screenshot appears in target folder

## Architecture

### Core Components

**ScreenshotCoordinator** (`Core/ScreenshotCoordinator.swift`)

- Singleton coordinator that orchestrates the capture flow
- Manages capture state and last captured image
- Checks for valid target path before capture
- Shows HUD with preview/status after capture
- **Important:** Creates new ProjectPathStore() instance in capture() method rather than using injected dependency (potential issue)

**ScreenCaptureService** (`Core/ScreenCaptureService.swift`)

- Handles actual screen capture using ScreenCaptureKit
- Uses `SCScreenshotManager.captureImage()` which requires macOS 14+
- For macOS 13 support, would need to implement SCStreamOutput delegate pattern
- Captures main display with cursor enabled

**ProjectPathStore** (`Core/ProjectPathStore.swift`)

- Manages persistent target folder selection using security-scoped bookmarks
- Stores bookmark data in UserDefaults for sandboxed file access across app launches
- Calls `startAccessingSecurityScopedResource()` to maintain access
- **Important:** Creates new instance in ScreenshotCoordinator instead of using shared instance

**HUDWindowController & HUDView** (`HUD/`)

- Displays floating "liquid glass" preview window with capture status
- Shows captured image preview and save status
- Auto-dismisses after successful save

### Keyboard Shortcuts

Uses [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) package for global hotkeys:

- Default shortcut: Cmd+Shift+6 (defined in `Hotkey.swift`)
- Registered in `LiquidGlassShotApp.init()` via `KeyboardShortcuts.onKeyUp(for: .captureScreenshot)`
- Settings view provides UI to customize shortcut using `KeyboardShortcuts.Recorder`

### State Management

- SwiftUI with `@StateObject` and `@EnvironmentObject` pattern
- `ProjectPathStore` injected into views via `.environmentObject()`
- `ScreenshotCoordinator.shared` singleton accessed globally for hotkey capture

### File Naming

Screenshots saved with format: `Screenshot YYYY-MM-DD HH-MM-SS.png`

- Generated in `ScreenshotCoordinator.capture()` using `Date().formatted()`
- Colons and slashes replaced with hyphens for filesystem compatibility

## System Requirements & Permissions

**Platform:**

- macOS 13+ (Package.swift platform requirement)
- macOS 14+ for simple ScreenCaptureKit API (current implementation)

**Required Permissions:**

- **Screen Recording**: Required by ScreenCaptureKit (Info.plist: `NSScreenCaptureDescription`)
- **App Sandbox**: Enabled in entitlements with user-selected file read/write access
- User must grant Screen Recording permission in System Settings → Privacy & Security

**Security-Scoped Bookmarks:**

- Used to persist folder access across app launches in sandboxed environment
- ProjectPathStore creates bookmark when folder selected via NSOpenPanel
- Bookmark resolved on app launch and resource access maintained via `startAccessingSecurityScopedResource()`

## Key Files

- `Package.swift` - Swift Package Manager configuration, defines dependency on KeyboardShortcuts
- `LiquidGlassShotApp.swift` - App entry point, sets up environment objects and hotkey handler
- `build-app.sh` - Script to build standalone .app bundle with code signing
- `LiquidGlassShot.entitlements` - App Sandbox and file access entitlements
- `Sources/LiquidGlassShot/Info.plist` - Bundle metadata and permission descriptions

## Known Architecture Issues

1. **ProjectPathStore instance creation:** ScreenshotCoordinator creates new `ProjectPathStore()` instance in `capture()` method rather than using the shared instance from environment. This works because UserDefaults is shared, but breaks reactive updates.

2. **macOS 13 support incomplete:** Current ScreenCaptureService implementation throws error on macOS 13. Would need SCStreamOutput delegate implementation for full 13+ support as documented in plan.

## Dependencies

- **KeyboardShortcuts** (1.14.0+): Global keyboard shortcut registration and UI recorder
  - GitHub: https://github.com/sindresorhus/KeyboardShortcuts
  - Used for `.captureScreenshot` shortcut name extension
