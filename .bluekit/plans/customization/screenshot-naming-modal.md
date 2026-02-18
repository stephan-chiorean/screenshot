# Screenshot Naming Modal - Implementation Plan

## Feature Overview

Add a modal dialog that appears after capturing a screenshot (Cmd+Shift+6) to let the user name the screenshot before saving it.

## Current Behavior

1. User presses Cmd+Shift+6
2. Screenshot is captured immediately
3. Saved with timestamp filename: `"Screenshot 2-15-2026, 10-31-34 PM.png"`
4. HUD shows preview

## Desired Behavior

1. User presses Cmd+Shift+6
2. Screenshot is captured (held in memory)
3. **Modal appears asking for filename**
4. User types a name (e.g., "login-screen")
5. User presses Enter or clicks Save
6. Screenshot saved as `"login-screen.png"` (or with timestamp appended)
7. HUD shows preview

## UI/UX Decisions

### Modal Design

**Input Requirements:**
- Text field for filename
- Pre-filled with suggested name (timestamp or "Screenshot")
- "Save" button (or Enter key)
- "Cancel" button (or Esc key)

**Appearance:**
- Center of screen (like macOS save dialog)
- Floating window (similar to HUD)
- Focus immediately on text field
- Auto-select existing text for quick overwrite

**Optional Features:**
- Checkbox: "Use timestamp suffix" (adds timestamp to custom name)
- Preview thumbnail in modal
- Recent names suggestion dropdown

### Filename Handling

**Options:**

**Option A: Pure custom name**
- User types: "login-screen"
- Saves as: `"login-screen.png"`
- Conflict handling: Append number if exists (login-screen-1.png)

**Option B: Custom name + timestamp**
- User types: "login-screen"
- Saves as: `"login-screen-2026-02-15-10-31-34.png"`
- No conflicts (timestamp ensures uniqueness)

**Option C: Hybrid with checkbox**
- Modal has checkbox: "Add timestamp"
- Checked: `"login-screen-2026-02-15-10-31-34.png"`
- Unchecked: `"login-screen.png"` (with conflict handling)

**Recommendation:** Start with **Option A** (simplest), add Option C later if needed.

## Implementation Plan

### Step 1: Create the Naming Modal View

**New file:** `Sources/LiquidGlassShot/NamingModal/NamingModalView.swift`

```swift
import SwiftUI

struct NamingModalView: View {
    @Binding var filename: String
    let onSave: (String) -> Void
    let onCancel: () -> Void

    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        VStack(spacing: 16) {
            Text("Name Your Screenshot")
                .font(.headline)

            TextField("Enter filename", text: $filename)
                .textFieldStyle(.roundedBorder)
                .focused($isTextFieldFocused)
                .onSubmit {
                    onSave(filename)
                }

            HStack {
                Button("Cancel") {
                    onCancel()
                }
                .keyboardShortcut(.escape)

                Button("Save") {
                    onSave(filename)
                }
                .keyboardShortcut(.return)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 300)
        .onAppear {
            isTextFieldFocused = true
        }
    }
}
```

**Key features:**
- Text field auto-focused on appear
- Enter key saves
- Escape key cancels
- Clean, simple layout

### Step 2: Create the Naming Modal Window Controller

**New file:** `Sources/LiquidGlassShot/NamingModal/NamingModalWindowController.swift`

```swift
import SwiftUI
import AppKit

class NamingModalWindowController {
    private var window: NSWindow?
    private var completion: ((String?) -> Void)?

    func show(defaultName: String, completion: @escaping (String?) -> Void) {
        self.completion = completion

        let contentView = NamingModalView(
            filename: .constant(defaultName),
            onSave: { [weak self] name in
                self?.dismiss(with: name)
            },
            onCancel: { [weak self] in
                self?.dismiss(with: nil)
            }
        )

        let hostingController = NSHostingController(rootView: contentView)

        let window = NSWindow(contentViewController: hostingController)
        window.styleMask = [.titled, .closable]
        window.title = "Name Screenshot"
        window.level = .floating
        window.center()
        window.makeKeyAndOrderFront(nil)
        window.isMovableByWindowBackground = true

        self.window = window

        // Make app active so window appears on top
        NSApp.activate(ignoringOtherApps: true)
    }

    private func dismiss(with filename: String?) {
        window?.close()
        window = nil
        completion?(filename)
        completion = nil
    }
}
```

**Key features:**
- Floating window (appears on top)
- Centered on screen
- Completion callback with optional filename (nil if cancelled)
- Activates app to ensure visibility

### Step 3: Modify ScreenshotCoordinator

**File:** `Sources/LiquidGlassShot/Core/ScreenshotCoordinator.swift`

**Current capture() method (simplified):**
```swift
@MainActor
func capture() async {
    guard let url = ProjectPathStore().targetProjectPath else { return }

    isCapturing = true
    defer { isCapturing = false }

    do {
        let image = try await screenCaptureService.captureMainDisplay()
        lastCapturedImage = image

        if let data = ImageEncoding.createPNGData(from: image) {
            // Generate filename with timestamp
            let filename = "Screenshot \(Date().formatted(...)).png"
            let fileURL = url.appendingPathComponent(filename)

            try data.write(to: fileURL)

            // Show HUD
            let hud = HUDWindowController(image: image, status: "Saved to \(url.lastPathComponent)")
            hud.show()
        }
    } catch {
        print("Capture failed: \(error)")
    }
}
```

**New capture() method with naming modal:**
```swift
@MainActor
func capture() async {
    guard let url = ProjectPathStore().targetProjectPath else {
        print("No target path set")
        return
    }

    isCapturing = true
    defer { isCapturing = false }

    do {
        // Small delay for UI feedback
        try await Task.sleep(nanoseconds: 200_000_000)

        // Capture the screenshot
        let image = try await screenCaptureService.captureMainDisplay()
        lastCapturedImage = image

        // Generate PNG data
        guard let data = ImageEncoding.createPNGData(from: image) else {
            print("Failed to encode image")
            return
        }

        // Generate default filename (timestamp)
        let defaultName = "Screenshot \(Date().formatted(date: .numeric, time: .standard))"
            .replacingOccurrences(of: ":", with: "-")
            .replacingOccurrences(of: "/", with: "-")

        // Show naming modal and wait for user input
        await withCheckedContinuation { continuation in
            let modal = NamingModalWindowController()
            modal.show(defaultName: defaultName) { [weak self] customName in
                guard let self = self else {
                    continuation.resume()
                    return
                }

                // User cancelled
                guard let name = customName, !name.isEmpty else {
                    print("Screenshot cancelled")
                    continuation.resume()
                    return
                }

                // Save with custom name
                Task { @MainActor in
                    let filename = "\(name).png"
                    let fileURL = url.appendingPathComponent(filename)

                    do {
                        // Handle file conflicts
                        let finalURL = self.resolveFileConflict(url: fileURL)
                        try data.write(to: finalURL)
                        print("Saved to \(finalURL.path)")

                        // Show HUD
                        let hud = HUDWindowController(image: image, status: "Saved as \(finalURL.lastPathComponent)")
                        hud.show()
                    } catch {
                        print("Save failed: \(error)")
                        let hud = HUDWindowController(image: nil, status: "Save failed")
                        hud.show()
                    }

                    continuation.resume()
                }
            }
        }
    } catch {
        print("Capture failed: \(error)")
        let hud = HUDWindowController(image: nil, status: "Capture failed")
        hud.show()
    }
}

// Helper: Handle file conflicts
private func resolveFileConflict(url: URL) -> URL {
    var finalURL = url
    var counter = 1

    while FileManager.default.fileExists(atPath: finalURL.path) {
        let nameWithoutExtension = url.deletingPathExtension().lastPathComponent
        let directory = url.deletingLastPathComponent()
        finalURL = directory.appendingPathComponent("\(nameWithoutExtension)-\(counter).png")
        counter += 1
    }

    return finalURL
}
```

**Key changes:**
- Capture happens first (screenshot taken)
- Modal shown with default timestamp name
- User input awaited with continuation
- Save happens after user confirms
- File conflict handling (append number if file exists)

### Step 4: Update Project Structure

Create new directory for modal components:
```
Sources/LiquidGlassShot/NamingModal/
├── NamingModalView.swift
└── NamingModalWindowController.swift
```

### Step 5: Handle Edge Cases

#### Case 1: User Types Invalid Filename

**Problem:** User types `"/"` or other invalid characters

**Solution:** Sanitize filename in modal
```swift
private func sanitizeFilename(_ name: String) -> String {
    let invalidCharacters = CharacterSet(charactersIn: "/\\:*?\"<>|")
    return name.components(separatedBy: invalidCharacters).joined(separator: "-")
}
```

#### Case 2: User Types Empty String

**Problem:** User deletes all text and presses Save

**Solution:** Use default timestamp name
```swift
guard let name = customName, !name.isEmpty else {
    // Use default timestamp name
    let filename = defaultName + ".png"
    // ... save with default name
}
```

#### Case 3: File Already Exists

**Problem:** User types "login-screen", file already exists

**Solution:** Auto-append number (handled by `resolveFileConflict()`)
- First: `login-screen.png`
- Exists: `login-screen-1.png`
- Exists: `login-screen-2.png`

#### Case 4: User Cancels Modal

**Problem:** User presses Escape or Cancel

**Solution:** Don't save screenshot, just close modal
```swift
guard let name = customName else {
    print("Screenshot cancelled")
    return
}
```

### Step 6: Optional Enhancements (Future)

#### Enhancement 1: Preview Thumbnail
Show small thumbnail of screenshot in modal:
```swift
struct NamingModalView: View {
    let image: CGImage?

    var body: some View {
        VStack {
            if let image = image {
                Image(decorative: image, scale: 1.0)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 100)
            }
            // ... rest of UI
        }
    }
}
```

#### Enhancement 2: Timestamp Suffix Checkbox
Let user optionally add timestamp:
```swift
struct NamingModalView: View {
    @State private var addTimestamp = false

    var body: some View {
        VStack {
            // ...
            Toggle("Add timestamp", isOn: $addTimestamp)
            // ...
        }
    }
}
```

Then in save logic:
```swift
let filename = addTimestamp
    ? "\(name)-\(timestamp).png"
    : "\(name).png"
```

#### Enhancement 3: Recent Names
Store recent names in UserDefaults:
```swift
class RecentFilenames {
    static func add(_ name: String) {
        var recents = UserDefaults.standard.stringArray(forKey: "recentFilenames") ?? []
        recents.insert(name, at: 0)
        recents = Array(recents.prefix(10)) // Keep last 10
        UserDefaults.standard.set(recents, forKey: "recentFilenames")
    }

    static func get() -> [String] {
        return UserDefaults.standard.stringArray(forKey: "recentFilenames") ?? []
    }
}
```

## Files to Create/Modify

### New Files
- `Sources/LiquidGlassShot/NamingModal/NamingModalView.swift`
- `Sources/LiquidGlassShot/NamingModal/NamingModalWindowController.swift`

### Modified Files
- `Sources/LiquidGlassShot/Core/ScreenshotCoordinator.swift`
  - Update `capture()` method
  - Add `resolveFileConflict()` helper
  - Add `sanitizeFilename()` helper

## Testing Plan

### Manual Testing

1. **Basic flow:**
   - Press Cmd+Shift+6
   - Modal appears with default name
   - Type custom name "test-screenshot"
   - Press Enter
   - Verify file saved as "test-screenshot.png"
   - HUD shows confirmation

2. **Cancel flow:**
   - Press Cmd+Shift+6
   - Modal appears
   - Press Escape (or click Cancel)
   - Verify screenshot NOT saved
   - Modal closes

3. **File conflict:**
   - Save screenshot as "duplicate"
   - Press Cmd+Shift+6 again
   - Type "duplicate"
   - Press Enter
   - Verify saves as "duplicate-1.png"

4. **Invalid characters:**
   - Type "test/screenshot:file"
   - Verify saves as "test-screenshot-file.png" (sanitized)

5. **Empty name:**
   - Delete all text
   - Press Enter
   - Verify uses default timestamp name

6. **Keyboard shortcuts:**
   - Verify Enter key saves
   - Verify Escape key cancels
   - Verify text field auto-focused

### Edge Cases

- Multiple rapid screenshots (queue handling)
- Very long filenames (truncate?)
- Unicode/emoji in filenames
- Screenshot while modal is open (prevent?)

## Implementation Steps

### Phase 1: Basic Modal (MVP)
1. Create `NamingModalView.swift` with basic UI
2. Create `NamingModalWindowController.swift` with show/dismiss logic
3. Update `ScreenshotCoordinator.swift` to show modal
4. Add filename sanitization
5. Test basic flow

### Phase 2: Conflict Handling
1. Add `resolveFileConflict()` method
2. Test file conflict scenarios
3. Update HUD to show actual saved filename

### Phase 3: Polish
1. Add keyboard shortcuts (Enter/Escape)
2. Auto-focus text field
3. Auto-select existing text
4. Center window on screen
5. Test all edge cases

### Phase 4: Optional Enhancements (Future)
1. Add preview thumbnail
2. Add timestamp checkbox
3. Add recent names dropdown
4. Add user preferences (always timestamp, etc.)

## User Preferences (Future)

Consider adding settings in `SettingsView.swift`:
- [ ] Always add timestamp suffix
- [ ] Default naming pattern
- [ ] Auto-increment numbers
- [ ] Ask for name every time vs. quick save with timestamp

## Migration Path

**For users who want old behavior:**
Add a setting: "Ask for name before saving"
- ON: Show modal (new behavior)
- OFF: Use timestamp (old behavior)

This maintains backward compatibility.

## Success Criteria

- [ ] Modal appears after screenshot capture
- [ ] User can name screenshot before saving
- [ ] Enter key saves, Escape cancels
- [ ] Text field auto-focused and pre-filled
- [ ] Invalid characters sanitized
- [ ] File conflicts handled (auto-increment)
- [ ] Empty name uses default timestamp
- [ ] HUD shows correct final filename
- [ ] No crashes or freezes
- [ ] Works with rapid screenshots

## Summary

**What:** Add a naming modal after screenshot capture

**Why:** Give users control over screenshot filenames instead of always using timestamps

**How:**
1. Capture screenshot
2. Show modal with text field
3. User enters name
4. Save with custom name (or default if cancelled)

**Complexity:** Medium (new window management, async flow, conflict handling)

**Timeline:**
- MVP: 2-3 hours
- Polish + edge cases: 1-2 hours
- Optional enhancements: 2-4 hours
