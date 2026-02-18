# State Management

## Overview

LiquidGlassShot uses SwiftUI's built-in state management with `@StateObject`, `@EnvironmentObject`, and `@Published` properties.

## State Containers

### 1. ScreenshotCoordinator (ObservableObject)

**Scope:** Global singleton (`ScreenshotCoordinator.shared`)

**State Properties:**
```swift
@Published var isCapturing: Bool = false
@Published var lastCapturedImage: NSImage?
```

**Purpose:**
- Orchestrates capture flow
- Maintains capture state for UI feedback
- Stores last captured image for HUD display

**Access Pattern:**
- Injected as `@EnvironmentObject` in views
- Accessed directly as `.shared` in hotkey handler

### 2. ProjectPathStore (ObservableObject)

**Scope:** Instance created in App, injected via environment

**State Properties:**
```swift
@Published var targetProjectPath: URL?
```

**Purpose:**
- Manages persistent target folder selection
- Handles security-scoped bookmark creation/resolution
- Provides reactive updates when folder changes

**Persistence:**
- Stores bookmark data in `UserDefaults.standard`
- Key: `"targetProjectBookmark"`

## Known Issue: Instance Creation Pattern

**Problem:**
ScreenshotCoordinator creates a new `ProjectPathStore()` instance in its `capture()` method instead of using the shared instance from the environment.

**Current Code (ScreenshotCoordinator.swift):**
```swift
func capture() async {
    let store = ProjectPathStore()  // ❌ Creates new instance
    guard let targetURL = store.targetProjectPath else {
        return
    }
    // ...
}
```

**Why It Works:**
- UserDefaults is a shared singleton
- Both instances read from same UserDefaults storage
- No data corruption occurs

**Why It's Wrong:**
- Breaks reactive updates
- `@Published` changes in the new instance don't propagate to views
- Violates dependency injection pattern

**Correct Pattern:**
```swift
// Should accept injected store
func capture(using store: ProjectPathStore) async {
    guard let targetURL = store.targetProjectPath else {
        return
    }
    // ...
}
```

## State Update Flow

### Folder Selection Flow
```
User clicks "Select" button
         │
         ▼
NSOpenPanel.begin()
         │
         ▼
ProjectPathStore.setTargetURL(_)
         │
         ├─► Create security-scoped bookmark
         ├─► Save bookmark to UserDefaults
         └─► Set @Published targetProjectPath
                  │
                  ▼
         SwiftUI automatically updates:
         - ContentView (shows folder path)
         - StatusRow (green checkmark)
```

### Capture State Flow
```
User triggers capture
         │
         ▼
ScreenshotCoordinator.capture()
         │
         ├─► Set isCapturing = true
         │        │
         │        ▼
         │   UI shows loading state
         │
         ├─► Perform capture
         │
         ├─► Set lastCapturedImage
         │
         └─► Set isCapturing = false
                  │
                  ▼
         HUDView shows preview
```

## SwiftUI Property Wrappers Used

- **@StateObject** - Creates and owns ObservableObject (App level)
- **@EnvironmentObject** - Receives injected ObservableObject (Views)
- **@Published** - Marks properties that trigger view updates
- **@State** - Local view state (hasScreenRecordingPermission)

## Best Practices Followed

✅ Single source of truth per state domain
✅ Observable objects for shared state
✅ Environment injection for dependency management
✅ Published properties for reactive updates

## Best Practices Violated

❌ ScreenshotCoordinator creates new ProjectPathStore instead of using injected instance
