# Implementation Plan

# LiquidGlassShot (macOS) — Screenshot → Target Project (default)

A **macOS-only** screenshot app with a “liquid glass” HUD and a **global keyboard shortcut** (or UI button). You **set a target project path once**; it **persists**. When you take a screenshot, it **automatically saves** the PNG to that folder. No delete flow, no Quick Keep—just capture → save there.

**Core behavior:**
- **Settings:** Set (and persist) a **target project path** (folder).
- **Capture:** Global shortcut or “Capture” button → capture screen → **save PNG to that path** with a clear filename (e.g. `Screenshot 2025-01-28 14-30-45.png`).
- Optional: Brief HUD with preview + “Saved to [path]” or a small notification, then auto-dismiss.

**Stack:**
- **SwiftUI** for UI
- **ScreenCaptureKit** for capture
- **KeyboardShortcuts** (Sindre Sorhus) for global hotkey + recorder in Settings
- **UserDefaults** (or `@AppStorage`) for persisting the target path
- **FileManager** for writing PNGs to the chosen directory

**Removed from previous plan:** Delete, Quick Keep, auto-delete, Photos/PhotoKit, TempStore for 5‑min keep, AutoDeleteScheduler. No Photos permission required unless you add it later.

---

## 0) System Requirements

- macOS **13+** (ScreenCaptureKit)
- Xcode **15+**, Swift 5.9+

Screen capture requires **Screen Recording** permission in System Settings.

---

## 1) Create the Xcode Project

1. Xcode → **File → New → Project → App**
2. Product Name: `LiquidGlassShot`
3. Interface: **SwiftUI**, Language: **Swift**
4. Bundle Identifier: e.g. `com.yourname.LiquidGlassShot`

---

## 2) Add Swift Package Dependency

**KeyboardShortcuts**  
Xcode → Project → Package Dependencies → Add:  
`https://github.com/sindresorhus/KeyboardShortcuts`

---

## 3) Info.plist / Permissions

No Photos keys needed for “save to folder” only.  
ScreenCaptureKit will trigger **Screen Recording** at runtime; if denied, show a short message or link to System Settings → Privacy → Screen Recording.

---

## 4) App Capabilities

- **App Sandbox** if targeting MAS; enable **File Access: User Selected File** (or Read/Write for the chosen folder) so the app can write to the user-picked project directory.  
  Alternatively use **Security-Scoped Bookmark** for the chosen folder so it persists across launches.

---

## 5) File Structure

```
LiquidGlassShot/
  LiquidGlassShotApp.swift
  ContentView.swift
  SettingsView.swift
  Hotkey.swift

HUD/
  HUDWindowController.swift
  HUDView.swift

Core/
  ScreenshotCoordinator.swift
  ScreenCaptureService.swift
  ProjectPathStore.swift    // persist + resolve target path (and bookmark if needed)
  ImageEncoding.swift       // CGImage → PNG Data
```

**Removed:** `PhotoLibraryService`, `TempStore` (Quick Keep), `AutoDeleteScheduler`.  
**Added:** `ProjectPathStore` — persistence and (optionally) security-scoped bookmark for the target folder.

---

## 6) Persisted Target Project Path

### 6.1 ProjectPathStore

- **Stored value:** Target directory path (string) and optionally a **security-scoped bookmark** (Data) so the sandboxed app can write to the folder after restart.
- **API:**
  - `var targetProjectPath: URL?` — get/set the chosen folder (from picker).
  - On set: save path and, if sandboxed, create and store a security-scoped bookmark; on get, resolve bookmark if needed so the app can access the URL.
- Use **UserDefaults** (or `@AppStorage` in SwiftUI) for the path string and bookmark data.  
  If not using sandbox, persisting the path string is enough; on launch, create `URL(fileURLWithPath:)` and use it for writing.

### 6.2 Settings UI

- **SettingsView:**  
  - Global shortcut recorder (KeyboardShortcuts).  
  - **“Target project folder”:**  
    - Button “Choose folder…” → `NSOpenPanel` (canChooseDirectories: true, canChooseFiles: false).  
    - On select: pass URL to `ProjectPathStore`, persist path + bookmark.  
  - Display current folder path (e.g. truncated) or “Not set”.  
  - If no folder is set, capture can show an alert: “Please set a target project in Settings.”

---

## 7) Capture → Save to Target Path

### 7.1 Flow

1. User triggers capture (global shortcut or “Capture” button).
2. **If no target path set:** show alert or in-app message: “Set a target project in Settings.”
3. **If target path set:**  
   - Show HUD (optional but nice).  
   - Run capture (ScreenCaptureKit, same as current plan).  
   - On success:  
     - Generate filename, e.g. `Screenshot 2025-01-28 14-30-45.png` (locale-friendly date/time).  
     - Resolve target URL from `ProjectPathStore` (bookmark if needed).  
     - Write PNG data to `targetURL/appendingPathComponent(filename)`.  
     - If you use HUD: set status to “Saved to [path]” and auto-dismiss after ~1 s.  
     - Optional: reveal file in Finder or show in a small notification.

### 7.2 ScreenshotCoordinator (simplified)

- **State:** `previewImage`, `statusText`, `latestImageData` (PNG).
- **Dependencies:** `ScreenCaptureService`, `ProjectPathStore`.
- **capture():**  
  - Check `ProjectPathStore.targetProjectPath`. If nil, set status “Set a target project in Settings” and return (or show alert).  
  - Show HUD, run `captureService.captureMainDisplayPNG()`, then:  
    - Save to target path via `ProjectPathStore` (write PNG to that directory).  
    - Update status, then `dismissSoon()`.
- **No** `actionDelete`, `actionQuickKeep`, `actionKeep` — one path: save to project folder.

### 7.3 HUD (simplified)

- **HUDView:**  
  - Preview image (as now).  
  - Single status line: “Saved to [project path]” or “Saving…” / “Capture failed…”.  
  - Optional: “Open folder” button.  
  - No Delete / Quick Keep / Keep buttons.  
  - Auto-dismiss after success (e.g. 1 second).

---

## 8) Filename and Write

- **Format:** e.g. `Screenshot 2025-01-28 14-30-45.png` (date + time, no colons for filesystem).  
- **Write:** `FileManager.default.createFile(atPath:url.path, contents: pngData)` or `pngData.write(to: url)`.  
- **Errors:** If write fails (e.g. permission, disk), show in status or alert: “Could not save to [path]. Check Settings.”

---

## 9) Security-Scoped Bookmark (if sandboxed)

- When user picks folder in NSOpenPanel, call `startAccessingSecurityScopedResource()` on the chosen URL, create bookmark with `bookmarkData(options:includingResourceValuesForKeys:relativeTo:)`, store in UserDefaults, then `stopAccessingSecurityScopedResource()`.  
- On next launch, resolve URL from bookmark, call `startAccessingSecurityScopedResource()` before writing, then (when done) you can keep it for the session or follow Apple’s guidance for long-lived access.

---

## 10) Behavior Summary

- **Settings:** User sets a **target project path** (folder). It **persists** (path + optional bookmark).  
- **Capture:** Shortcut or button → capture → **save PNG to that folder** with a clear name.  
- **No** delete, Quick Keep, or Photos; no auto-delete. Just “set project → screenshot goes there.”

---

## 11) Optional Polish

- Menu bar app: hide main window, “Capture” from menu.  
- Notification: “Screenshot saved to [folder]” via `NSUserNotification` / `UNUserNotificationCenter`.  
- “Open folder” in HUD or in Settings next to current path.  
- Clipboard: copy PNG on capture as well as saving to file.

---

## 12) References

- Apple: [ScreenCaptureKit – Capturing screen content in macOS](https://developer.apple.com/documentation/ScreenCaptureKit/capturing-screen-content-in-macos)
- [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts) (Swift package)
- Apple: [Security-Scoped Bookmarks](https://developer.apple.com/documentation/foundation/nsurl/1413073-bookmarkdata) for sandboxed file access
