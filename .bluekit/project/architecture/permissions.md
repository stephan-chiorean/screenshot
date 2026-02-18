# Permissions & Sandboxing

## Required Permissions

### 1. Screen Recording Permission

**Type:** Privacy permission (TCC - Transparency, Consent, and Control)

**Why Required:**
- ScreenCaptureKit framework requires explicit user consent
- Prevents unauthorized screen recording by apps

**User Prompt:**
- First shown when app attempts to capture screen
- Configured in Info.plist: `NSScreenCaptureDescription`

**How to Check:**
```swift
let hasPermission = CGPreflightScreenCaptureAccess()
```

**How to Request:**
```swift
CGRequestScreenCaptureAccess()
```

**System Settings Location:**
- System Settings → Privacy & Security → Screen & System Audio Recording

### 2. File System Access (Security-Scoped Bookmarks)

**Type:** App Sandbox file access

**Why Required:**
- App is fully sandboxed (LiquidGlassShot.entitlements)
- Cannot access arbitrary folders without user permission
- Must use security-scoped URLs for persistent access

**How It Works:**
1. User selects folder via `NSOpenPanel` (no permission needed)
2. App creates **security-scoped bookmark** from selected URL
3. Bookmark data saved to UserDefaults
4. On app launch, bookmark resolved to URL
5. Call `startAccessingSecurityScopedResource()` to maintain access

**Implementation:** See `ProjectPathStore.swift`

## App Sandbox Configuration

**File:** `LiquidGlassShot.entitlements`

**Key Entitlements:**
```xml
<key>com.apple.security.app-sandbox</key>
<true/>

<key>com.apple.security.files.user-selected.read-write</key>
<true/>
```

**What This Means:**
- App runs in sandbox (isolated from system)
- Can read/write to user-selected folders only
- Cannot access network, contacts, calendar, etc. (not needed)

## Permission Flow

### Screen Recording Permission Flow

```
App Launch
    │
    ▼
ContentView.onAppear()
    │
    ├─► CGPreflightScreenCaptureAccess()
    │   └─► Returns true/false
    │
    └─► If false: CGRequestScreenCaptureAccess()
        └─► Shows system dialog

User Grants Permission
    │
    ▼
Permission stored in TCC database
    │
    ▼
App can now capture screen
```

### File Access Permission Flow

```
User Clicks "Select Folder"
    │
    ▼
NSOpenPanel.begin()
    │
    └─► User selects folder
        └─► Returns URL with temporary access

ProjectPathStore.setTargetURL(url)
    │
    ├─► Create bookmark: url.bookmarkData()
    ├─► Save to UserDefaults
    └─► Set targetProjectPath

App Restart
    │
    ▼
ProjectPathStore.init()
    │
    ├─► Load bookmark from UserDefaults
    ├─► Resolve bookmark to URL
    └─► url.startAccessingSecurityScopedResource()
        └─► Maintains access until stopAccessing()
```

## Permission States

### Screen Recording Permission
- **Not Determined:** Never requested, will prompt on first request
- **Denied:** User denied, must be changed in System Settings
- **Granted:** Can capture screen

### File Access Permission
- **No Folder Selected:** targetProjectPath = nil
- **Folder Selected:** targetProjectPath set, bookmark persisted
- **Access Lost:** Bookmark resolution fails (folder deleted, permissions revoked)

## Error Scenarios

### 1. Screen Recording Denied
**Detection:** `CGPreflightScreenCaptureAccess()` returns false
**User Action:** Open System Settings button shown
**Recovery:** User must manually grant permission in System Settings

### 2. No Target Folder
**Detection:** `ProjectPathStore.targetProjectPath == nil`
**User Action:** "Select Folder" button shown
**Recovery:** User selects folder via NSOpenPanel

### 3. Bookmark Resolution Fails
**Detection:** `URL(resolvingBookmarkData:)` throws error
**User Action:** Treat as "No Target Folder"
**Recovery:** User must reselect folder

## Security Considerations

### Security-Scoped Bookmarks
- ✅ Bookmark data is opaque (cannot be forged)
- ✅ Persists across app launches
- ✅ Survives folder moves/renames (uses file system IDs)
- ⚠️ Invalidated if folder deleted
- ⚠️ Must call `stopAccessingSecurityScopedResource()` when done (not currently done)

### Screen Recording
- ✅ Cannot be bypassed programmatically
- ✅ User sees app name in System Settings
- ✅ Can be revoked at any time by user
- ⚠️ App must handle permission denial gracefully

## Code Signing & Hardened Runtime

**Build Script:** `build-app.sh`

**Code Signing:**
```bash
codesign --force --deep --sign - \
    --entitlements LiquidGlassShot.entitlements \
    LiquidGlassShot.app
```

**Why Required:**
- macOS requires code-signed apps for Screen Recording permission
- Entitlements must be embedded during signing
- Ad-hoc signature (`--sign -`) sufficient for local development
- Production requires Developer ID certificate

## Testing Permissions

### Reset Screen Recording Permission
```bash
# Requires admin access
tccutil reset ScreenCapture
```

### Clear Target Folder
```bash
defaults delete com.yourcompany.LiquidGlassShot targetProjectBookmark
```
