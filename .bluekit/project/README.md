# LiquidGlassShot - Project DNA

**Last Updated:** 2026-02-14

## Overview

LiquidGlassShot is a macOS screenshot utility that captures screenshots and saves them directly to a user-selected project folder. Built with SwiftUI and ScreenCaptureKit, it provides global keyboard shortcuts and a "liquid glass" HUD preview.

## Platform & Requirements

- **Minimum macOS:** 13.0 (Ventura)
- **Recommended macOS:** 14.0+ (for simplified ScreenCaptureKit API)
- **Language:** Swift 5.9+
- **UI Framework:** SwiftUI
- **Package Manager:** Swift Package Manager

## Project Structure

```
LiquidGlassShot/
├── Sources/LiquidGlassShot/
│   ├── LiquidGlassShotApp.swift      # App entry point
│   ├── main.swift                     # Custom main entry
│   ├── ContentView.swift              # Main UI
│   ├── SettingsView.swift             # Settings UI
│   ├── Hotkey.swift                   # Keyboard shortcut definitions
│   ├── Core/                          # Business logic
│   │   ├── ScreenshotCoordinator.swift
│   │   ├── ScreenCaptureService.swift
│   │   ├── ProjectPathStore.swift
│   │   └── ImageEncoding.swift
│   ├── HUD/                           # Preview window
│   │   ├── HUDWindowController.swift
│   │   └── HUDView.swift
│   └── Info.plist                     # Bundle metadata
├── Package.swift                      # SPM configuration
├── LiquidGlassShot.entitlements      # Sandbox permissions
└── build-app.sh                       # Build script
```

## Key Features

1. **Global Keyboard Shortcut** - Capture screenshots from anywhere (Cmd+Shift+6 default)
2. **Project Folder Selection** - Save directly to chosen folder (persistent via security-scoped bookmarks)
3. **HUD Preview** - "Liquid glass" floating preview of captured screenshot
4. **Sandboxed** - Fully sandboxed with proper entitlements
5. **Native macOS** - Built with SwiftUI and ScreenCaptureKit

## Dependencies

- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) (1.14.0+) - Global hotkey support

## Documentation Map

- **[Setup](./setup/)** - ⭐ Start here! First-time setup, development workflow, System Settings
- **[Architecture](./architecture/)** - High-level design, state management, permissions model
- **[Core](./core/)** - Business logic components
- **[UI](./ui/)** - User interface components
- **[Configuration](./configuration/)** - Build configuration, entitlements, metadata
- **[Build](./build/)** - Build process and distribution

## Current State

**Version:** Development (no releases yet)

**Status:** Active development

**Known Issues:**
- ProjectPathStore instance creation pattern (see architecture/state-management.md)
- macOS 13 support incomplete (ScreenCaptureKit API differences)
