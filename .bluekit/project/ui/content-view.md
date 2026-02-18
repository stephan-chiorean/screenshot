# ContentView

**File:** `Sources/LiquidGlassShot/ContentView.swift`

**Type:** SwiftUI View

## Purpose

Main application window showing app status, target folder, permissions, and keyboard shortcut configuration.

## Responsibilities

1. **Display App Status** - Show current state (folder selected, permissions granted, etc.)
2. **Folder Selection** - Provide UI to select target folder
3. **Permission Checking** - Check and request Screen Recording permission
4. **Settings Navigation** - Link to keyboard shortcut settings

## Structure

```swift
struct ContentView: View {
    @EnvironmentObject var screenshotCoordinator: ScreenshotCoordinator
    @EnvironmentObject var projectPathStore: ProjectPathStore
    @State private var hasScreenRecordingPermission = false

    var body: some View {
        VStack {
            // Header with icon and title
            // Status rows (folder, permission, shortcut)
        }
        .onAppear {
            checkScreenRecordingPermission()
        }
    }
}
```

## UI Layout

```
┌─────────────────────────────────────┐
│              📷                      │
│       LiquidGlassShot                │
│                                      │
├─────────────────────────────────────┤
│  ✅  Target Folder                  │
│      /Users/.../Screenshot   [Change]│
├─────────────────────────────────────┤
│  ⚠️  Screen Recording Permission    │
│      Not granted  [Open System Settings]│
├─────────────────────────────────────┤
│  ⌘  Capture Shortcut                │
│      ⌘⇧6 (default)         [Change] │
└─────────────────────────────────────┘
```

### Header Section

```swift
VStack(spacing: 12) {
    Image(systemName: "camera.viewfinder")
        .imageScale(.large)
        .foregroundColor(.accentColor)
        .font(.system(size: 50))

    Text("LiquidGlassShot")
        .font(.title)
        .fontWeight(.bold)
}
```

### Status Rows

Uses reusable `StatusRow` component (defined in same file).

#### Row 1: Target Folder

```swift
StatusRow(
    icon: projectPathStore.targetProjectPath != nil ? "checkmark.circle.fill" : "xmark.circle.fill",
    iconColor: projectPathStore.targetProjectPath != nil ? .green : .red,
    title: "Target Folder",
    subtitle: projectPathStore.targetProjectPath?.path ?? "Not selected",
    action: {
        Button(projectPathStore.targetProjectPath != nil ? "Change" : "Select") {
            selectProjectFolder()
        }
    }
)
```

**States:**
- ✅ Green checkmark + folder path + "Change" button
- ❌ Red X + "Not selected" + "Select" button

#### Row 2: Screen Recording Permission

```swift
StatusRow(
    icon: hasScreenRecordingPermission ? "checkmark.circle.fill" : "xmark.circle.fill",
    iconColor: hasScreenRecordingPermission ? .green : .orange,
    title: "Screen Recording Permission",
    subtitle: hasScreenRecordingPermission ? "Granted" : "Not granted",
    action: {
        Group {
            if !hasScreenRecordingPermission {
                Button("Open System Settings") {
                    openSystemSettings()
                }
            } else {
                EmptyView()
            }
        }
    }
)
```

**States:**
- ✅ Green checkmark + "Granted" + no button
- ⚠️ Orange X + "Not granted" + "Open System Settings" button

#### Row 3: Keyboard Shortcut

```swift
StatusRow(
    icon: "command.circle.fill",
    iconColor: .blue,
    title: "Capture Shortcut",
    subtitle: shortcutDescription,
    action: {
        Group {
            Button("Change") {
                // Open settings window
                NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
            }
        }
    }
)
```

**Always shows:**
- ⌘ Blue icon + current shortcut + "Change" button

## StatusRow Component

### Interface

```swift
struct StatusRow<Action: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let action: () -> Action
}
```

**Generic `Action` View:**
- Allows different action buttons per row
- Can be `Button`, `EmptyView()`, or any View

### Layout

```
[Icon] Title                 [Action Button]
       Subtitle
```

## Functions

### Check Screen Recording Permission

```swift
private func checkScreenRecordingPermission() {
    hasScreenRecordingPermission = CGPreflightScreenCaptureAccess()

    if !hasScreenRecordingPermission {
        CGRequestScreenCaptureAccess()
    }
}
```

**Flow:**
1. Check current permission status
2. If not granted, request permission (shows system dialog)
3. Update `@State` variable (triggers UI update)

### Open System Settings

```swift
private func openSystemSettings() {
    if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
        NSWorkspace.shared.open(url)
    }
}
```

**Opens:** System Settings → Privacy & Security → Screen Recording

### Select Project Folder

```swift
private func selectProjectFolder() {
    let panel = NSOpenPanel()
    panel.canChooseFiles = false
    panel.canChooseDirectories = true
    panel.allowsMultipleSelection = false
    panel.message = "Select the project folder where screenshots will be saved"

    panel.begin { response in
        if response == .OK, let url = panel.url {
            projectPathStore.setTargetURL(url)
        }
    }
}
```

**Flow:**
1. Create and configure NSOpenPanel
2. Show folder selection dialog
3. If user selects folder, call `projectPathStore.setTargetURL()`
4. ProjectPathStore creates bookmark and updates `@Published` property
5. SwiftUI automatically updates UI

## Reactive Updates

### Folder Selection Updates

```
User selects folder in NSOpenPanel
         │
         ▼
projectPathStore.setTargetURL(url)
         │
         ▼
@Published targetProjectPath = url
         │
         ▼
SwiftUI detects change (Combine)
         │
         ▼
ContentView re-renders
         │
         ├─► StatusRow shows new folder path
         ├─► Icon changes to green checkmark
         └─► Button text changes to "Change"
```

### Permission Check Updates

```
checkScreenRecordingPermission()
         │
         ▼
@State hasScreenRecordingPermission = true/false
         │
         ▼
ContentView re-renders
         │
         ├─► StatusRow shows new status
         ├─► Icon changes color
         └─► Button appears/disappears
```

## Keyboard Shortcut Description

```swift
private var shortcutDescription: String {
    if let shortcut = KeyboardShortcuts.getShortcut(for: .captureScreenshot) {
        return shortcut.description
    }
    return "⌘⇧6 (default)"
}
```

**Purpose:**
- Shows current keyboard shortcut
- Falls back to default if not set
- Uses KeyboardShortcuts library for description formatting

## Dependencies

### Framework Dependencies
- **SwiftUI** - View, State, EnvironmentObject
- **AppKit** - NSOpenPanel, NSWorkspace, NSApp
- **CoreGraphics** - CGPreflightScreenCaptureAccess, CGRequestScreenCaptureAccess
- **KeyboardShortcuts** - getShortcut(for:)

### Internal Dependencies
- ScreenshotCoordinator (via @EnvironmentObject)
- ProjectPathStore (via @EnvironmentObject)

## Window Configuration

```swift
.frame(minWidth: 500, minHeight: 400)
```

**Fixed minimum size:**
- Width: 500pt
- Height: 400pt

**Reason:** Ensures UI elements don't get cramped

## Known Issues

### 1. Group Wrapper Needed for Conditional Views

**Problem:**
```swift
action: {
    if !hasScreenRecordingPermission {
        Button(...) { }
    } else {
        EmptyView()
    }
}
```

**Solution (current):**
```swift
action: {
    Group {
        if !hasScreenRecordingPermission {
            Button(...) { }
        } else {
            EmptyView()
        }
    }
}
```

**Why:** SwiftUI requires `action: () -> Action` to always return a View, not optional.

## Future Enhancements

1. **Capture History** - Show recent screenshots
2. **Quick Capture Button** - Trigger capture from UI
3. **Folder Quick-Switch** - Dropdown for multiple target folders
4. **Permission Auto-Refresh** - Detect permission changes automatically
5. **Dark Mode Support** - Optimize colors for dark mode
6. **Animations** - Smooth transitions when states change
