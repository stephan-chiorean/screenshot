# App Entry Point

**Files:**
- `Sources/LiquidGlassShot/LiquidGlassShotApp.swift` - SwiftUI App struct
- `Sources/LiquidGlassShot/main.swift` - Custom main entry

## Purpose

Defines the app lifecycle, sets up environment objects, and registers global keyboard shortcuts.

## LiquidGlassShotApp.swift

### Structure

```swift
@main
struct LiquidGlassShotApp: App {
    @StateObject private var screenshotCoordinator = ScreenshotCoordinator.shared
    @StateObject private var projectPathStore = ProjectPathStore()

    init() {
        setupKeyboardShortcuts()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(screenshotCoordinator)
                .environmentObject(projectPathStore)
        }
        .commands {
            // Remove unwanted menu items
        }

        Settings {
            SettingsView()
                .environmentObject(projectPathStore)
        }
    }
}
```

### Responsibilities

1. **Environment Object Creation**
   - Creates `ScreenshotCoordinator.shared` as `@StateObject`
   - Creates `ProjectPathStore()` as `@StateObject`
   - Injects both into view hierarchy via `.environmentObject()`

2. **Keyboard Shortcut Registration**
   - Sets up global hotkey handler in `init()`
   - Registers callback for `.captureScreenshot` shortcut

3. **Scene Configuration**
   - Main `WindowGroup` with ContentView
   - Settings scene with SettingsView
   - Custom commands (menu configuration)

### Keyboard Shortcut Setup

```swift
private func setupKeyboardShortcuts() {
    KeyboardShortcuts.onKeyUp(for: .captureScreenshot) { [weak self] in
        guard let coordinator = self?.screenshotCoordinator else { return }

        Task {
            await coordinator.capture()
        }
    }
}
```

**Flow:**
1. User presses global hotkey (Cmd+Shift+6 by default)
2. `KeyboardShortcuts.onKeyUp` callback fires
3. Creates async `Task` to run capture
4. Calls `coordinator.capture()` asynchronously

**Why async Task:**
- `capture()` is async function
- Callback is synchronous
- Task bridges sync → async

### Environment Object Pattern

```swift
// Created as @StateObject (owned by app)
@StateObject private var screenshotCoordinator = ScreenshotCoordinator.shared
@StateObject private var projectPathStore = ProjectPathStore()

// Injected into views
.environmentObject(screenshotCoordinator)
.environmentObject(projectPathStore)

// Accessed in views as @EnvironmentObject
// (See ContentView.swift, SettingsView.swift)
@EnvironmentObject var screenshotCoordinator: ScreenshotCoordinator
@EnvironmentObject var projectPathStore: ProjectPathStore
```

## main.swift

### Purpose

Custom main entry point (alternative to `@main` attribute).

**Current Usage:** Not actively used (LiquidGlassShotApp has `@main`)

**Typical Pattern:**

```swift
import AppKit
import SwiftUI

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate

_ = NSApplicationMain(CommandLine.argc, CommandLine.unsafeArgv)
```

**When to use custom main:**
- Need custom `NSApplicationDelegate`
- Pre-app initialization logic
- Custom app lifecycle handling

**Current:** Not needed (SwiftUI App handles everything)

## App Lifecycle

### Launch Sequence

```
1. main() or @main entry
   │
   ▼
2. LiquidGlassShotApp.init()
   ├─► setupKeyboardShortcuts()
   └─► Register global hotkey handler
   │
   ▼
3. Create @StateObject instances
   ├─► ScreenshotCoordinator.shared
   └─► ProjectPathStore()
       └─► Loads bookmark from UserDefaults
   │
   ▼
4. body evaluated (scene creation)
   ├─► WindowGroup with ContentView
   │   └─► Inject environment objects
   └─► Settings with SettingsView
       └─► Inject environment objects
   │
   ▼
5. Views appear
   ├─► ContentView.onAppear()
   │   └─► Check screen recording permission
   └─► App running
```

### Termination Sequence

```
User quits app (Cmd+Q)
   │
   ▼
App will terminate
   │
   ├─► @StateObject instances deinitialize
   │   ├─► ScreenshotCoordinator cleanup (if any)
   │   └─► ProjectPathStore cleanup
   │       └─► Should call stopAccessingSecurityScopedResource()
   │
   └─► App terminates
```

## Menu Configuration

### Default Menus

macOS apps get standard menus by default:
- App menu (LiquidGlassShot)
- File, Edit, View, Window, Help

### Custom Commands

```swift
.commands {
    // Can add/remove/modify menu items
    CommandGroup(replacing: .newItem) {
        // Remove "New" menu item
    }

    CommandGroup(after: .appSettings) {
        // Add custom menu items
    }
}
```

**Current:** Uses default menus (no customization)

## Settings Window

### Configuration

```swift
Settings {
    SettingsView()
        .environmentObject(projectPathStore)
}
```

**Access:**
- Menu: LiquidGlassShot → Settings... (Cmd+,)
- Keyboard: Cmd+,

**Scene Type:** `Settings`
- Single instance (not multiple windows)
- Survives window close (reopens same instance)
- macOS manages window lifecycle

## Dependencies

### Framework Dependencies
- **SwiftUI** - App, Scene, View, StateObject, EnvironmentObject
- **AppKit** - NSApplication (for menu configuration)
- **KeyboardShortcuts** - Global hotkey registration

### Internal Dependencies
- ScreenshotCoordinator
- ProjectPathStore
- ContentView
- SettingsView

## Known Issues

### 1. Weak Self in Keyboard Shortcut

```swift
KeyboardShortcuts.onKeyUp(for: .captureScreenshot) { [weak self] in
    guard let coordinator = self?.screenshotCoordinator else { return }
    // ...
}
```

**Why weak?**
- Prevents retain cycle (KeyboardShortcuts → closure → self → KeyboardShortcuts)
- Allows app to deinitialize cleanly

**Issue:**
- If `self` (the App struct) is deallocated, hotkey stops working
- In practice, App struct lives for app lifetime, so not a problem

## Testing Considerations

### Integration Testing
- Test keyboard shortcut registration
- Test environment object injection
- Test settings window opens

### Manual Testing
1. Launch app
2. Press global hotkey (Cmd+Shift+6)
3. Verify capture triggered
4. Open Settings (Cmd+,)
5. Verify settings window appears

## Future Enhancements

1. **Menu Bar Icon** - Add menu bar (status bar) presence
2. **Custom Menus** - Add capture history, recent folders
3. **Launch at Login** - SMLoginItemSetEnabled integration
4. **App Delegate** - Custom lifecycle handling if needed
5. **Multiple Windows** - Support multiple concurrent windows
