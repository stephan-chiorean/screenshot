# ProjectPathStore

**File:** `Sources/LiquidGlassShot/Core/ProjectPathStore.swift`

**Type:** `ObservableObject`

## Purpose

Manages persistent storage of the user-selected target folder using security-scoped bookmarks. Enables the app to save screenshots to a specific folder across app launches, even in a sandboxed environment.

## Responsibilities

1. **Target Folder Management** - Store and retrieve target folder URL
2. **Security-Scoped Bookmarks** - Create and resolve bookmarks for sandboxed access
3. **Persistence** - Save bookmark data to UserDefaults
4. **Resource Access** - Maintain access to security-scoped resource

## Interface

### Public Properties

```swift
@Published var targetProjectPath: URL?
```

**Purpose:** Currently selected target folder

**Reactivity:** SwiftUI views automatically update when this changes

### Public Methods

```swift
func setTargetURL(_ url: URL)
```

**Purpose:** Set new target folder and create bookmark

**Side Effects:**
- Creates security-scoped bookmark
- Saves bookmark to UserDefaults
- Updates `targetProjectPath` (triggers UI update)

## Implementation Details

### Initialization

```swift
init() {
    // Load bookmark from UserDefaults
    if let bookmarkData = UserDefaults.standard.data(forKey: "targetProjectBookmark") {
        // Resolve bookmark to URL
        var isStale = false
        let url = try? URL(
            resolvingBookmarkData: bookmarkData,
            options: .withSecurityScope,
            bookmarkDataIsStale: &isStale
        )

        // Start accessing security-scoped resource
        if let url = url {
            _ = url.startAccessingSecurityScopedResource()
            targetProjectPath = url
        }
    }
}
```

**Flow:**
1. Check UserDefaults for saved bookmark
2. If found, resolve bookmark to URL
3. Start accessing the security-scoped resource
4. Set `targetProjectPath` for reactive UI

### Setting Target URL

```swift
func setTargetURL(_ url: URL) {
    // Create security-scoped bookmark
    let bookmarkData = try? url.bookmarkData(
        options: .withSecurityScope,
        includingResourceValuesForKeys: nil,
        relativeTo: nil
    )

    // Save to UserDefaults
    if let data = bookmarkData {
        UserDefaults.standard.set(data, forKey: "targetProjectBookmark")
    }

    // Start accessing resource
    _ = url.startAccessingSecurityScopedResource()

    // Update published property (triggers UI update)
    targetProjectPath = url
}
```

**Flow:**
1. Create bookmark from URL (includes security scope)
2. Save bookmark data to UserDefaults
3. Start accessing the resource
4. Update `targetProjectPath` (publishes change)

## Security-Scoped Bookmarks Deep Dive

### Why Needed?

macOS App Sandbox restricts file system access. Without bookmarks:
- ❌ Cannot access folders after app restart
- ❌ Temporary access only during NSOpenPanel session
- ❌ Bookmark data persists access rights

### How It Works

1. **User selects folder via NSOpenPanel**
   - Grants temporary access to selected folder
   - Returns URL with security scope

2. **Create bookmark**
   ```swift
   let bookmark = url.bookmarkData(options: .withSecurityScope)
   ```
   - Creates opaque data representing access rights
   - Data is cryptographically protected

3. **Save bookmark**
   ```swift
   UserDefaults.standard.set(bookmark, forKey: "targetProjectBookmark")
   ```
   - Persists across app launches
   - Survives folder renames/moves (uses file system IDs)

4. **Resolve bookmark on next launch**
   ```swift
   let url = try URL(resolvingBookmarkData: bookmark, options: .withSecurityScope)
   ```
   - Recreates URL with security scope
   - May fail if folder deleted or permissions revoked

5. **Start accessing resource**
   ```swift
   url.startAccessingSecurityScopedResource()
   ```
   - **CRITICAL:** Must call before accessing folder
   - Must be balanced with `stopAccessingSecurityScopedResource()` (not currently done)

### Bookmark Stale Flag

```swift
var isStale = false
let url = try URL(resolvingBookmarkData: bookmark, bookmarkDataIsStale: &isStale)

if isStale {
    // Bookmark still works, but should be recreated
    // (folder was moved/renamed)
    let newBookmark = try url.bookmarkData(options: .withSecurityScope)
    // Save newBookmark
}
```

**Current Implementation:** Checks `isStale` but doesn't recreate bookmark

## UserDefaults Storage

### Key
```swift
"targetProjectBookmark"
```

### Value
```swift
Data  // Opaque bookmark data, typically ~500-1000 bytes
```

### Why UserDefaults?
- ✅ Simple persistence API
- ✅ Automatic synchronization
- ✅ App-scoped (not shared between apps)
- ⚠️ Not encrypted (bookmark data is safe to store in clear)

## State Management Integration

### Environment Object Pattern

```swift
// In LiquidGlassShotApp.swift
@StateObject private var projectPathStore = ProjectPathStore()

var body: some Scene {
    WindowGroup {
        ContentView()
            .environmentObject(projectPathStore)
    }
}
```

### View Usage

```swift
// In ContentView.swift
@EnvironmentObject var projectPathStore: ProjectPathStore

var body: some View {
    if let path = projectPathStore.targetProjectPath {
        Text("Saving to: \(path.path)")
    } else {
        Text("No folder selected")
    }
}
```

### Reactivity

```swift
// When setTargetURL() is called:
targetProjectPath = url  // @Published property

// SwiftUI automatically:
// 1. Detects change
// 2. Re-renders all views using projectPathStore
// 3. Updates UI (ContentView, StatusRow, etc.)
```

## Known Issues

### 1. Resource Not Released

**Problem:**
```swift
_ = url.startAccessingSecurityScopedResource()
// Never calls url.stopAccessingSecurityScopedResource()
```

**Impact:**
- Resource held for app lifetime
- Not a critical issue (released on app termination)
- Better practice: stop accessing when no longer needed

**Fix:**
```swift
deinit {
    targetProjectPath?.stopAccessingSecurityScopedResource()
}
```

### 2. Instance Creation in ScreenshotCoordinator

**Problem:** ScreenshotCoordinator creates new instance instead of using injected one

**See:** [architecture/state-management.md](../architecture/state-management.md)

## Error Scenarios

### 1. Bookmark Resolution Fails

**Causes:**
- Folder was deleted
- Permissions revoked
- Disk unmounted (external drive)

**Behavior:**
```swift
let url = try? URL(resolvingBookmarkData: bookmark)  // Returns nil
targetProjectPath = nil  // Falls back to "no folder selected"
```

### 2. Bookmark Creation Fails

**Causes:**
- URL doesn't have security scope (shouldn't happen with NSOpenPanel)
- Insufficient permissions

**Behavior:**
```swift
let bookmark = try? url.bookmarkData(...)  // Returns nil
// Bookmark not saved, but URL still set temporarily
targetProjectPath = url  // Works until app restart
```

## Testing Considerations

**Manual Testing:**
1. Select folder
2. Verify saved to UserDefaults: `defaults read com.yourcompany.LiquidGlassShot`
3. Restart app
4. Verify folder still selected
5. Move folder, verify still works (bookmark follows)
6. Delete folder, verify graceful fallback

**Automated Testing Challenges:**
- Security-scoped bookmarks require real file system
- NSOpenPanel requires user interaction
- UserDefaults must be mocked or use test suite

## Future Enhancements

1. **Multiple target folders** - Quick-switch between projects
2. **Recent folders list** - Track recently used folders
3. **Folder validation** - Check folder still exists/accessible
4. **Bookmark refresh** - Recreate stale bookmarks automatically
5. **Resource management** - Properly stop accessing when not needed
