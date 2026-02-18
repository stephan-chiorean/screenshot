# ScreenCaptureService

**File:** `Sources/LiquidGlassShot/Core/ScreenCaptureService.swift`

**Type:** Service class

## Purpose

Handles low-level screen capture using macOS ScreenCaptureKit framework. Abstracts the complexity of ScreenCaptureKit API from the rest of the app.

## Responsibilities

1. **Screen Capture** - Captures screenshot of main display
2. **Display Detection** - Identifies main display to capture
3. **API Version Handling** - Uses appropriate ScreenCaptureKit API based on macOS version

## Interface

### Public Methods

```swift
func captureMainDisplay() async throws -> NSImage
```

**Returns:** NSImage of captured screenshot

**Throws:** ScreenCaptureError or system errors

## Implementation Details

### macOS 14+ Implementation (Current)

```swift
import ScreenCaptureKit

func captureMainDisplay() async throws -> NSImage {
    // 1. Get main display
    let displays = try await SCShareableContent.current.displays
    guard let mainDisplay = displays.first else {
        throw ScreenCaptureError.noDisplaysAvailable
    }

    // 2. Capture using simplified API (macOS 14+)
    let image = try await SCScreenshotManager.captureImage(
        contentFilter: SCContentFilter(display: mainDisplay),
        configuration: SCStreamConfiguration()
    )

    // 3. Convert CGImage to NSImage
    return NSImage(cgImage: image, size: .zero)
}
```

**Advantages:**
- Simple API
- Single async call
- No delegate/stream setup

**Disadvantages:**
- Requires macOS 14+
- Not compatible with macOS 13

### macOS 13 Implementation (Needed, Not Implemented)

**Would require:**
```swift
// Create stream with configuration
let stream = SCStream(filter: filter, configuration: config, delegate: self)

// Add output handler
try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: queue)

// Start stream
try await stream.startCapture()

// Wait for frame in delegate
func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer)

// Stop stream
try await stream.stopCapture()
```

**Why not implemented:**
- More complex (requires delegate pattern)
- More code (stream lifecycle management)
- Current focus on macOS 14+

## Configuration Options

### Display Selection
**Current:** Always captures first display (usually main display)

**Possible Enhancement:**
- Let user choose which display to capture
- Capture all displays
- Capture specific window instead of full screen

### Capture Options (SCStreamConfiguration)

```swift
var config = SCStreamConfiguration()

// Resolution
config.width = 1920
config.height = 1080

// Frame rate (for streaming, not screenshots)
config.minimumFrameInterval = CMTime(value: 1, timescale: 60)

// Color space
config.colorSpaceName = CGColorSpace.sRGB

// Cursor inclusion
config.showsCursor = true  // Include cursor in capture
```

**Current:** Uses default configuration (includes cursor)

## Error Handling

### Possible Errors

1. **No Displays Available**
   - Rare edge case
   - Would happen if no displays connected (unlikely on Mac)

2. **Permission Denied**
   - Screen Recording permission not granted
   - Thrown by ScreenCaptureKit

3. **Capture Failed**
   - System-level failure
   - Hardware issue

### Error Types

```swift
enum ScreenCaptureError: Error {
    case noDisplaysAvailable
    case permissionDenied
    case captureFailed(underlying: Error)
}
```

## Dependencies

### Framework Dependencies
- **ScreenCaptureKit** - macOS 13+ framework for screen capture
- **AppKit** - NSImage
- **CoreGraphics** - CGImage

### System Requirements
- **macOS 13+** - ScreenCaptureKit available
- **macOS 14+** - SCScreenshotManager.captureImage() available (current implementation)

## Platform Compatibility

### Current Implementation
```swift
@available(macOS 14.0, *)
func captureMainDisplay() async throws -> NSImage {
    // Uses SCScreenshotManager.captureImage()
}
```

### Full 13+ Support
```swift
func captureMainDisplay() async throws -> NSImage {
    if #available(macOS 14.0, *) {
        // Use SCScreenshotManager.captureImage()
    } else {
        // Use SCStream with delegate pattern
    }
}
```

## Performance Considerations

### Capture Speed
- **macOS 14+:** Single async call, fast (~100-200ms)
- **macOS 13:** Stream setup overhead, slower (~500ms first capture)

### Memory Usage
- NSImage created in memory
- Full screen resolution (e.g., 2560x1600 = ~13MB uncompressed)
- Released after HUD display and save

### Thread Safety
- All ScreenCaptureKit calls are async
- Can be called from any thread
- Returns NSImage on completion

## Usage Example

```swift
let service = ScreenCaptureService()

do {
    let screenshot = try await service.captureMainDisplay()
    // screenshot is NSImage, ready to display or save
} catch {
    // Handle error (permission, no displays, etc.)
}
```

## Testing Considerations

**Challenges:**
- Requires actual screen capture permission
- Cannot easily mock ScreenCaptureKit framework
- Depends on hardware (displays)

**Possible Approaches:**
- Protocol-based abstraction: `ScreenCaptureProviding`
- Mock implementation for tests
- Test on real device only (integration tests)

## Future Enhancements

1. **Multi-display support** - Capture specific display or all displays
2. **Window capture** - Capture specific window instead of full screen
3. **Region selection** - Capture user-selected region
4. **macOS 13 compatibility** - Implement SCStream delegate pattern
5. **Configuration options** - Expose cursor, resolution, color space options
