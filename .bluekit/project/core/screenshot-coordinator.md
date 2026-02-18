# ScreenshotCoordinator

**File:** `Sources/LiquidGlassShot/Core/ScreenshotCoordinator.swift`

**Type:** `ObservableObject` (Singleton)

## Purpose

Orchestrates the entire screenshot capture flow from trigger to save to HUD display. Acts as the central coordinator between UI, capture service, storage, and preview.

## Responsibilities

1. **Coordinate Capture Flow** - Manages the sequence: capture → save → show preview
2. **State Management** - Tracks capture state and last captured image
3. **Error Handling** - Validates preconditions (target folder exists)
4. **HUD Management** - Shows/hides preview window with status

## Interface

### Public Properties

```swift
@Published var isCapturing: Bool
@Published var lastCapturedImage: NSImage?
```

### Public Methods

```swift
func capture() async
```

**Trigger Points:**
- Global keyboard shortcut (Hotkey handler in LiquidGlassShotApp)
- UI button click (if implemented)

## Implementation Details

### Capture Flow

```swift
func capture() async {
    // 1. Create ProjectPathStore instance (⚠️ issue - should inject)
    let store = ProjectPathStore()

    // 2. Validate target folder exists
    guard let targetURL = store.targetProjectPath else {
        await showError("No target folder selected")
        return
    }

    // 3. Update state
    await MainActor.run {
        isCapturing = true
    }

    // 4. Capture screenshot
    let service = ScreenCaptureService()
    let image = try await service.captureMainDisplay()

    // 5. Generate filename
    let filename = "Screenshot \(timestamp).png"
    let fileURL = targetURL.appendingPathComponent(filename)

    // 6. Save to disk
    try ImageEncoding.savePNG(image, to: fileURL)

    // 7. Update state
    await MainActor.run {
        lastCapturedImage = image
        isCapturing = false
    }

    // 8. Show HUD preview
    await showHUD(image: image, status: "Saved")
}
```

### HUD Management

```swift
private var hudController: HUDWindowController?

func showHUD(image: NSImage, status: String) async {
    // Create or reuse HUD window controller
    // Show preview with image and status
    // Auto-dismiss after 2 seconds
}
```

## Dependencies

### Direct Dependencies
- **ScreenCaptureService** - Performs actual screen capture
- **ProjectPathStore** - Provides target folder URL (⚠️ creates new instance)
- **ImageEncoding** - Saves PNG to disk
- **HUDWindowController** - Shows preview window

### Framework Dependencies
- SwiftUI (ObservableObject, Published)
- AppKit (NSImage)
- ScreenCaptureKit (via ScreenCaptureService)

## Known Issues

### 1. ProjectPathStore Instance Creation

**Problem:**
```swift
let store = ProjectPathStore()  // Creates new instance
```

**Why It's Wrong:**
- Should use injected instance from environment
- Breaks reactive updates
- Violates dependency injection pattern

**Fix:**
```swift
// Add property
private let projectPathStore: ProjectPathStore

// Inject in init
init(projectPathStore: ProjectPathStore) {
    self.projectPathStore = projectPathStore
}

// Use in capture()
guard let targetURL = projectPathStore.targetProjectPath else { ... }
```

### 2. Error Handling Incomplete

**Current:** Errors silently fail or show generic HUD message

**Better:** Typed errors with specific user-facing messages
```swift
enum CaptureError: Error {
    case noTargetFolder
    case permissionDenied
    case captureFailed
    case saveFailed(URL, Error)
}
```

## Usage Example

### From Global Hotkey
```swift
// In LiquidGlassShotApp.swift
KeyboardShortcuts.onKeyUp(for: .captureScreenshot) { [weak self] in
    Task {
        await ScreenshotCoordinator.shared.capture()
    }
}
```

### From UI (Hypothetical)
```swift
// In ContentView or other view
Button("Capture Now") {
    Task {
        await coordinator.capture()
    }
}
.disabled(coordinator.isCapturing)
```

## State Transitions

```
[Idle]
  │
  │ capture() called
  ▼
[Capturing] (isCapturing = true)
  │
  ├─► Success
  │   ├─► lastCapturedImage = image
  │   ├─► isCapturing = false
  │   └─► Show HUD → [Idle]
  │
  └─► Error
      ├─► isCapturing = false
      └─► Show error HUD → [Idle]
```

## Thread Safety

- Methods marked with `async` run on background
- UI updates explicitly dispatched to `@MainActor`
- `@Published` properties automatically thread-safe (via Combine)

## Testing Considerations

**Current:** No unit tests

**Testable After Refactor:**
- Mock ScreenCaptureService
- Mock ProjectPathStore
- Mock HUDWindowController
- Verify state transitions
- Verify error handling paths
