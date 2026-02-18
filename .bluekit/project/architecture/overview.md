# Architecture Overview

## Design Philosophy

LiquidGlassShot follows a **coordinator pattern** with SwiftUI for the UI layer. The architecture separates concerns into:

1. **UI Layer** - SwiftUI views (ContentView, SettingsView, HUDView)
2. **Coordination Layer** - ScreenshotCoordinator orchestrates the capture flow
3. **Service Layer** - Specialized services (ScreenCaptureService, ProjectPathStore)

## Component Hierarchy

```
┌─────────────────────────────────────┐
│      LiquidGlassShotApp             │
│  (App Entry, Hotkey Registration)   │
└────────┬────────────────────────────┘
         │
         ├─► ContentView (Main UI)
         ├─► SettingsView (Settings UI)
         └─► Environment Objects:
              ├─► ScreenshotCoordinator.shared
              └─► ProjectPathStore()

┌─────────────────────────────────────┐
│    ScreenshotCoordinator            │
│   (Singleton Coordinator)           │
└────────┬────────────────────────────┘
         │
         ├─► ScreenCaptureService (capture logic)
         ├─► ProjectPathStore (persistence)
         └─► HUDWindowController (preview)
```

## Data Flow

### Screenshot Capture Flow

```
User Trigger (Hotkey/Button)
         │
         ▼
ScreenshotCoordinator.capture()
         │
         ├─► Check: ProjectPathStore.targetURL exists?
         │   └─► No: Show error
         │
         ├─► ScreenCaptureService.captureMainDisplay()
         │   └─► Returns NSImage
         │
         ├─► Generate filename (timestamp-based)
         │
         ├─► ImageEncoding.savePNG(to: targetURL)
         │   └─► Writes to disk
         │
         └─► HUDWindowController.show(image, status)
             └─► Auto-dismiss after 2s
```

## Key Patterns

### 1. Singleton Pattern
- **ScreenshotCoordinator.shared** - Single coordinator instance
- Used for global hotkey handler access

### 2. Environment Objects
- ProjectPathStore injected via `.environmentObject()`
- Enables reactive UI updates when target folder changes

### 3. Security-Scoped Bookmarks
- ProjectPathStore persists folder access via bookmarks
- Required for sandboxed app to access user-selected folders
- Bookmark resolved on app launch, resource access maintained

### 4. Async/Await
- Modern Swift concurrency throughout
- ScreenCaptureService uses async throws

## Threading Model

- **Main Thread:** All UI updates, SwiftUI views
- **Background Tasks:** Screenshot capture runs on background queue
- **@MainActor:** UI updates dispatched to main thread explicitly

## Error Handling

- Throws typed errors where appropriate
- User-facing errors shown via HUD status messages
- Permission errors trigger system settings prompt
