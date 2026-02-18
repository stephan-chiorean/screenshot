# HUD (Heads-Up Display)

**Files:**
- `Sources/LiquidGlassShot/HUD/HUDWindowController.swift` - Window management
- `Sources/LiquidGlassShot/HUD/HUDView.swift` - View content

## Purpose

Displays a floating "liquid glass" preview window showing the captured screenshot with status message. Provides visual feedback that capture succeeded and shows where file was saved.

## Architecture

```
HUDWindowController (NSWindowController)
    │
    └─► HUDView (SwiftUI View)
        ├─► Image preview
        └─► Status text
```

## HUDWindowController

**Type:** `NSWindowController` (AppKit)

**Why NSWindowController:**
- More control over window positioning and behavior
- Can create borderless, floating windows
- SwiftUI Scene API more limited for HUD-style windows

### Responsibilities

1. **Window Creation** - Create borderless, floating window
2. **Positioning** - Center window on screen
3. **Show/Hide** - Display and auto-dismiss HUD
4. **Lifecycle** - Manage window lifecycle

### Window Configuration

```swift
class HUDWindowController: NSWindowController {
    init(image: NSImage, status: String) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 350),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        // Window properties
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .stationary]

        // Content view
        window.contentView = NSHostingView(rootView: HUDView(image: image, status: status))

        // Center on screen
        window.center()

        super.init(window: window)
    }
}
```

### Window Style

**Style Mask:**
- `.borderless` - No title bar or borders
- `.nonactivatingPanel` - Doesn't steal focus when shown

**Visual Properties:**
- `isOpaque = false` - Allows transparency
- `backgroundColor = .clear` - Transparent background
- `hasShadow = true` - Drop shadow for depth

**Behavior:**
- `level = .floating` - Stays above other windows
- `.canJoinAllSpaces` - Visible on all Spaces/desktops
- `.stationary` - Doesn't move between Spaces

### Show and Auto-Dismiss

```swift
func show(duration: TimeInterval = 2.0) {
    window?.makeKeyAndOrderFront(nil)
    window?.orderFrontRegardless()

    // Auto-dismiss after duration
    DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
        self?.close()
    }
}
```

**Flow:**
1. Make window visible
2. Bring to front
3. Schedule auto-dismiss after 2 seconds
4. Close window

## HUDView

**Type:** SwiftUI View

### Structure

```swift
struct HUDView: View {
    let image: NSImage
    let status: String

    var body: some View {
        VStack(spacing: 16) {
            // Image preview
            Image(nsImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 250, height: 250)
                .cornerRadius(12)
                .shadow(radius: 4)

            // Status text
            Text(status)
                .font(.headline)
                .foregroundColor(.white)
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.black.opacity(0.8))
                .blur(radius: 10)
        )
    }
}
```

### Visual Design

**"Liquid Glass" Effect:**
```swift
.background(
    RoundedRectangle(cornerRadius: 16)
        .fill(Color.black.opacity(0.8))  // Semi-transparent black
        .blur(radius: 10)                // Blur for glass effect
)
```

**Result:**
- Semi-transparent dark background
- Blurred edges
- "Frosted glass" appearance
- Modern macOS aesthetic

### Layout

```
┌─────────────────────────┐
│  ╔═══════════════════╗  │
│  ║                   ║  │
│  ║   [Screenshot]    ║  │
│  ║     Preview       ║  │
│  ║                   ║  │
│  ╚═══════════════════╝  │
│                         │
│      Saved to ...       │
│                         │
└─────────────────────────┘
```

**Dimensions:**
- Image preview: 250x250pt (max, maintains aspect ratio)
- Padding: 24pt
- Total window: 300x350pt

## Usage Flow

### From ScreenshotCoordinator

```swift
// After successful capture
let hudController = HUDWindowController(
    image: capturedImage,
    status: "Saved to \(folderName)"
)
hudController.show(duration: 2.0)
```

### Complete Flow

```
Screenshot captured
         │
         ▼
Create HUDWindowController with image and status
         │
         ▼
Configure borderless, floating window
         │
         ▼
Create HUDView with image and status
         │
         ▼
Center window on screen
         │
         ▼
Show window (makeKeyAndOrderFront)
         │
         ▼
Schedule auto-dismiss (2 seconds)
         │
         ▼
Window visible
         │
         ▼
[2 seconds pass]
         │
         ▼
Close window
         │
         ▼
HUD dismissed
```

## Status Messages

### Typical Messages

**Success:**
```swift
"Saved to \(folderName)"
"Screenshot saved successfully"
```

**Errors:**
```swift
"Failed to save"
"No target folder selected"
"Permission denied"
```

**Current:** Simple text, no color coding or icons

## Positioning

### Center of Screen

```swift
window.center()
```

**Behavior:**
- Centers horizontally and vertically on main screen
- If multiple displays, centers on display with mouse cursor
- Always fully visible (never off-screen)

### Alternative Positioning (Possible)

**Near Mouse:**
```swift
let mouseLocation = NSEvent.mouseLocation
window.setFrameTopLeftPoint(mouseLocation)
```

**Bottom-Right Corner:**
```swift
let screenFrame = NSScreen.main?.visibleFrame ?? .zero
let windowFrame = window.frame
let x = screenFrame.maxX - windowFrame.width - 20
let y = screenFrame.minY + 20
window.setFrameOrigin(NSPoint(x: x, y: y))
```

**Current:** Center (most noticeable)

## Animation

### Current: No Animation

Window appears instantly, disappears instantly.

### Possible Animations

**Fade In/Out:**
```swift
window.alphaValue = 0
window.makeKeyAndOrderFront(nil)

NSAnimationContext.runAnimationGroup { context in
    context.duration = 0.2
    window.animator().alphaValue = 1.0
}

// Later, fade out
NSAnimationContext.runAnimationGroup { context in
    context.duration = 0.2
    window.animator().alphaValue = 0
} completionHandler: {
    window.close()
}
```

**Scale In:**
```swift
window.setFrame(smallFrame, display: false)

NSAnimationContext.runAnimationGroup { context in
    context.duration = 0.3
    context.timingFunction = CAMediaTimingFunction(name: .easeOut)
    window.animator().setFrame(normalFrame, display: true)
}
```

## Dependencies

### Framework Dependencies
- **AppKit** - NSWindowController, NSWindow, NSHostingView
- **SwiftUI** - View, Image, VStack
- **Foundation** - DispatchQueue

### Internal Dependencies
- None (standalone component)

## Known Issues

### 1. Window Controller Not Retained

**Potential Issue:**
```swift
// In ScreenshotCoordinator
let hudController = HUDWindowController(...)
hudController.show(duration: 2.0)
// hudController goes out of scope!
```

**Problem:**
- Local variable deallocated immediately
- Window might close prematurely if not retained

**Current Solution (implicit):**
- NSWindow retains its contentView
- contentView retains HUDView
- Window stays alive until closed

**Better Solution:**
```swift
// In ScreenshotCoordinator
private var hudController: HUDWindowController?

func showHUD() {
    hudController = HUDWindowController(...)
    hudController?.show(duration: 2.0)
}
```

### 2. No Error State Visual Distinction

**Problem:** Success and error messages look identical

**Better:**
- Red tint for errors
- Green tint for success
- Different icons (checkmark vs. X)

## Testing Considerations

### Manual Testing

1. Trigger screenshot capture
2. Verify HUD appears centered
3. Verify image preview shows captured screenshot
4. Verify status message correct
5. Verify HUD auto-dismisses after 2 seconds
6. Test on multiple displays

### Edge Cases

- Very tall/wide screenshots (aspect ratio handling)
- Tiny screenshots (upscaling quality)
- Multiple rapid captures (HUD stacking?)
- Capture while HUD showing (should create new HUD)

## Future Enhancements

1. **Animations** - Smooth fade in/out, scale effect
2. **Click to Dismiss** - Close HUD on click
3. **Click to Open File** - Open screenshot in Finder
4. **Drag to Share** - Drag image from HUD to other apps
5. **Error States** - Visual distinction for errors (red tint, icon)
6. **Copy to Clipboard** - Button to copy screenshot
7. **Multiple HUDs** - Stack or queue if multiple captures
8. **Position Preference** - Let user choose HUD position
9. **Duration Preference** - Configurable auto-dismiss duration
10. **Sound Effect** - Optional sound on capture

## Visual Design Notes

### "Liquid Glass" Aesthetic

**Inspired by:**
- macOS Big Sur+ design language
- Material Design
- iOS Control Center

**Key Elements:**
- Semi-transparency
- Blur effects
- Rounded corners
- Soft shadows
- Dark mode friendly

**Achieved via:**
```swift
.background(
    RoundedRectangle(cornerRadius: 16)
        .fill(Color.black.opacity(0.8))
        .blur(radius: 10)
)
```

### Accessibility

**Current:** Basic accessibility (image and text readable)

**Could improve:**
- VoiceOver support (announce "Screenshot saved")
- Increase contrast mode support
- Reduce motion support (skip animations)
