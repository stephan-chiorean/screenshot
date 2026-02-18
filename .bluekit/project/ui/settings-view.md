# SettingsView

**File:** `Sources/LiquidGlassShot/SettingsView.swift`

**Type:** SwiftUI View

## Purpose

Provides settings interface for configuring keyboard shortcuts. Accessed via Settings window (Cmd+,).

## Responsibilities

1. **Keyboard Shortcut Configuration** - Allow user to customize capture shortcut
2. **Settings UI** - Provide clean settings interface following macOS guidelines

## Structure

```swift
struct SettingsView: View {
    @EnvironmentObject var projectPathStore: ProjectPathStore

    var body: some View {
        Form {
            Section(header: Text("Keyboard Shortcuts")) {
                HStack {
                    Text("Capture Screenshot:")
                    Spacer()
                    KeyboardShortcuts.Recorder(for: .captureScreenshot)
                }
            }
        }
        .padding(20)
        .frame(width: 450, height: 250)
    }
}
```

## UI Layout

```
┌─────────────────────────────────┐
│  Keyboard Shortcuts             │
│                                 │
│  Capture Screenshot:  [⌘⇧6]    │
│                                 │
└─────────────────────────────────┘
```

### Form Structure

SwiftUI `Form` provides platform-appropriate layout:
- Automatic spacing
- Proper alignment
- macOS native appearance

### Section

```swift
Section(header: Text("Keyboard Shortcuts")) {
    // Content
}
```

**Purpose:**
- Groups related settings
- Provides visual hierarchy
- Room for additional settings in future

### Keyboard Shortcut Recorder

```swift
KeyboardShortcuts.Recorder(for: .captureScreenshot)
```

**Provided by:** [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) library

**Features:**
- Click to record new shortcut
- Validates shortcut conflicts
- Shows current shortcut
- Handles modifier keys (Cmd, Shift, Opt, Ctrl)
- Persists changes automatically

**User Interaction:**
1. Click recorder field
2. Press desired key combination
3. Shortcut automatically saved
4. Global hotkey handler updated

## Window Configuration

```swift
.padding(20)
.frame(width: 450, height: 250)
```

**Fixed size:**
- Width: 450pt
- Height: 250pt
- Padding: 20pt all sides

**Why fixed?**
- Settings window should be predictable size
- Prevents awkward resizing
- macOS convention for settings windows

## Settings Window Access

### From Menu
```
LiquidGlassShot → Settings... (Cmd+,)
```

### From ContentView
```swift
// "Change" button in keyboard shortcut row
NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
```

**System Behavior:**
- Opens Settings window if not open
- Brings to front if already open
- Single instance (cannot open multiple settings windows)

## Keyboard Shortcut Integration

### Definition (Hotkey.swift)

```swift
import KeyboardShortcuts

extension KeyboardShortcuts.Name {
    static let captureScreenshot = Self("captureScreenshot", default: .init(.six, modifiers: [.command, .shift]))
}
```

**Default:** Cmd+Shift+6

**Customizable:** User can change via Recorder

### Registration (LiquidGlassShotApp.swift)

```swift
KeyboardShortcuts.onKeyUp(for: .captureScreenshot) {
    // Trigger capture
}
```

**Automatic Update:**
- When user changes shortcut in Settings
- KeyboardShortcuts library automatically updates handler
- No manual re-registration needed

## Data Flow

```
User clicks Recorder field
         │
         ▼
User presses new shortcut (e.g., Cmd+Opt+S)
         │
         ▼
KeyboardShortcuts.Recorder validates
         │
         ├─► Valid: Save to UserDefaults
         └─► Invalid/Conflict: Show error
         │
         ▼
KeyboardShortcuts updates internal registry
         │
         ▼
Global hotkey handler automatically updated
         │
         ▼
New shortcut immediately active
```

## Dependencies

### Framework Dependencies
- **SwiftUI** - Form, Section, View
- **KeyboardShortcuts** - Recorder component, shortcut management

### Internal Dependencies
- ProjectPathStore (injected but not currently used)
- Hotkey.swift (defines `.captureScreenshot` name)

## Unused Environment Object

**Current Issue:**
```swift
@EnvironmentObject var projectPathStore: ProjectPathStore
```

**Problem:** ProjectPathStore injected but not used in SettingsView

**Why it's there:**
- Might be intended for future settings (target folder selection)
- Or copy-paste remnant

**Fix Options:**
1. Remove unused @EnvironmentObject
2. Add target folder setting to SettingsView

## Future Settings

### Possible Additions

1. **Target Folder Selection**
   ```swift
   Section(header: Text("Storage")) {
       HStack {
           Text("Save Location:")
           Text(projectPathStore.targetProjectPath?.path ?? "Not selected")
           Button("Change") { selectFolder() }
       }
   }
   ```

2. **Screenshot Format**
   ```swift
   Picker("Format:", selection: $selectedFormat) {
       Text("PNG").tag("png")
       Text("JPEG").tag("jpeg")
   }
   ```

3. **Filename Template**
   ```swift
   TextField("Filename Template:", text: $filenameTemplate)
   // Example: "Screenshot {date} {time}.png"
   ```

4. **HUD Duration**
   ```swift
   Slider(value: $hudDuration, in: 0...5) {
       Text("Preview Duration: \(hudDuration, specifier: "%.1f")s")
   }
   ```

5. **Launch at Login**
   ```swift
   Toggle("Launch at Login", isOn: $launchAtLogin)
   ```

## Settings Persistence

### Keyboard Shortcuts
**Stored by:** KeyboardShortcuts library in UserDefaults

**Key:** Managed by library (opaque)

**Automatic:** No manual persistence code needed

### Future Settings

Would use:
```swift
@AppStorage("screenshotFormat") private var format: String = "png"
@AppStorage("filenameTemplate") private var template: String = "Screenshot {date}.png"
```

## Testing Considerations

### Manual Testing

1. Open Settings (Cmd+,)
2. Click keyboard shortcut recorder
3. Press new shortcut (e.g., Cmd+Opt+S)
4. Verify shortcut saved
5. Close settings
6. Press new shortcut
7. Verify capture triggered with new shortcut

### Edge Cases

- Conflicting shortcuts (e.g., system shortcuts)
- Invalid shortcuts (e.g., just modifier keys)
- Special keys (F1-F12, media keys)

## macOS Settings Conventions

✅ **Followed:**
- Fixed window size
- Form layout
- Section organization
- Cmd+, to open

❌ **Could improve:**
- Tabs for multiple setting categories
- Help button with explanations
- Reset to defaults button

## Code Quality

### Strengths
- Clean, simple implementation
- Proper use of KeyboardShortcuts library
- SwiftUI Form for native appearance

### Improvements Needed
- Remove unused @EnvironmentObject
- Add more settings (format, folder, etc.)
- Add visual feedback for shortcut changes
