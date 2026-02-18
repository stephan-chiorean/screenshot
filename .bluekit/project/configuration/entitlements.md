# Entitlements

**File:** `LiquidGlassShot.entitlements`

**Type:** XML property list (.plist)

## Purpose

Defines app capabilities and sandbox permissions required by macOS. Must be embedded during code signing to take effect.

## What Are Entitlements?

**Entitlements** are special permissions that apps request from macOS:
- Hardened runtime capabilities
- App Sandbox permissions
- iCloud access
- Push notifications
- etc.

**Without entitlements:**
- App runs with minimal permissions
- Cannot access file system outside app bundle
- Cannot use certain APIs

**With entitlements:**
- App declares what it needs
- macOS enforces restrictions
- User knows what app can do

## File Structure

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key>
    <true/>

    <key>com.apple.security.files.user-selected.read-write</key>
    <true/>
</dict>
</plist>
```

## Entitlements Explained

### 1. App Sandbox

```xml
<key>com.apple.security.app-sandbox</key>
<true/>
```

**What it does:**
- Enables App Sandbox (app runs in isolated container)
- Restricts file system access
- Restricts network access
- Restricts IPC (inter-process communication)

**Why enable:**
- ✅ Security - Limits damage if app compromised
- ✅ Privacy - User control over what app can access
- ✅ Mac App Store requirement
- ✅ Best practice for modern macOS apps

**Without sandbox:**
- App can access any file user can access
- App can make network connections freely
- Easier for malware to spread

**With sandbox:**
- App isolated from system and other apps
- Must request specific permissions
- More secure by default

### 2. User-Selected Files (Read/Write)

```xml
<key>com.apple.security.files.user-selected.read-write</key>
<true/>
```

**What it does:**
- Allows read/write access to files/folders user explicitly selects
- Works with NSOpenPanel, NSSavePanel
- Enables security-scoped bookmarks

**Use case in LiquidGlassShot:**
- User selects target folder via NSOpenPanel
- App saves screenshots to that folder
- Access persists via security-scoped bookmark

**Without this entitlement:**
- Cannot save to user-selected folders
- NSOpenPanel still works but access is temporary (within panel session only)

## Other Common Entitlements (Not Used)

### Network Access

```xml
<key>com.apple.security.network.client</key>
<true/>
```

**Would allow:** Outgoing network connections

**Not needed for LiquidGlassShot** (no network features)

### Hardened Runtime

```xml
<key>com.apple.security.cs.allow-jit</key>
<true/>
```

**Would allow:** Just-In-Time compilation

**Not needed** (no JIT code)

### Camera Access

```xml
<key>com.apple.security.device.camera</key>
<true/>
```

**Would allow:** Camera access

**Not needed** (screenshots only, no camera)

## Embedding Entitlements

### During Code Signing

```bash
codesign --force --deep --sign - \
    --entitlements LiquidGlassShot.entitlements \
    LiquidGlassShot.app
```

**What happens:**
1. Code signer reads entitlements file
2. Embeds entitlements in app signature
3. macOS reads entitlements when app launches
4. macOS enforces restrictions based on entitlements

### Verification

```bash
codesign -d --entitlements - LiquidGlassShot.app
```

**Output:** XML showing embedded entitlements

**Example:**
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "...">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key>
    <true/>
    <key>com.apple.security.files.user-selected.read-write</key>
    <true/>
</dict>
</plist>
```

## Entitlements vs Info.plist

### Info.plist
- App metadata (name, version, identifier)
- Privacy descriptions (why app needs permissions)
- Display settings (icon, etc.)

### Entitlements
- Technical capabilities
- Sandbox permissions
- Runtime restrictions

### Privacy Permissions

**Require both:**

1. **Info.plist:** Usage description (user-facing text)
   ```xml
   <key>NSScreenCaptureDescription</key>
   <string>This app needs screen recording permission to capture screenshots.</string>
   ```

2. **Entitlements:** Capability declaration (system permission)
   ```xml
   <!-- Actually, Screen Recording doesn't use entitlements -->
   <!-- It uses TCC (Transparency, Consent, and Control) database -->
   ```

**Screen Recording is special:**
- No entitlement needed
- Controlled by TCC framework
- User grants in System Settings

## Sandbox Implications

### What's Allowed

✅ **With current entitlements:**
- Read/write to user-selected folders (via NSOpenPanel)
- Read app bundle resources
- Read/write to app container (sandboxed location)
- Screen recording (with TCC permission)

### What's Blocked

❌ **Without additional entitlements:**
- Network access (no downloads, API calls)
- Access to ~/Documents without user selection
- Access to other apps' data
- Execute other programs
- Use Accessibility APIs

### App Container

**Location:** `~/Library/Containers/com.yourcompany.LiquidGlassShot/`

**Structure:**
```
~/Library/Containers/com.yourcompany.LiquidGlassShot/
├── Data/
│   ├── Library/
│   │   └── Preferences/  ← UserDefaults stored here
│   ├── Documents/
│   └── tmp/
```

**Always accessible** (no entitlement needed)

## Development vs Distribution

### Development (Ad-hoc Signing)

```bash
codesign --sign - --entitlements LiquidGlassShot.entitlements LiquidGlassShot.app
```

**`--sign -`** = Ad-hoc signature (no certificate)

**Sufficient for:**
- Local testing
- Development
- Screen Recording permission

**Not sufficient for:**
- Mac App Store distribution
- Notarization
- Gatekeeper bypass

### Distribution (Developer ID)

```bash
codesign --sign "Developer ID Application: Your Name (TEAMID)" \
    --entitlements LiquidGlassShot.entitlements \
    --options runtime \
    LiquidGlassShot.app
```

**Requires:**
- Apple Developer account ($99/year)
- Developer ID certificate
- `--options runtime` (Hardened Runtime)

**Enables:**
- Distribution outside Mac App Store
- Notarization
- Users can run without security warnings

## Adding New Entitlements

### Example: Add Network Access

1. **Edit entitlements file:**
   ```xml
   <key>com.apple.security.network.client</key>
   <true/>
   ```

2. **Re-sign app:**
   ```bash
   ./build-app.sh  # Automatically signs with entitlements
   ```

3. **Test:**
   - Verify network calls work
   - Check embedded entitlements

### Example: Add Outgoing Connections

```xml
<key>com.apple.security.network.client</key>
<true/>
```

**Use case:** Check for app updates, telemetry, cloud sync

## Debugging Entitlement Issues

### Check Embedded Entitlements

```bash
codesign -d --entitlements - LiquidGlassShot.app
```

### Check App Signature

```bash
codesign -dvv LiquidGlassShot.app
```

**Output includes:**
- Signature validity
- Signing identity
- Entitlements
- Hardened Runtime flags

### Console Logs

**When entitlement missing:**
```
sandbox: LiquidGlassShot deny(1) file-write-data /Users/.../screenshot.png
```

**Solution:** Add appropriate entitlement

## Security Best Practices

### ✅ Minimal Entitlements

Only request entitlements you actually need:
- Don't add network if no network features
- Don't add camera if no camera features

### ✅ User-Selected Files Only

**Good:**
```xml
<key>com.apple.security.files.user-selected.read-write</key>
```

**Avoid:**
```xml
<key>com.apple.security.files.all</key>  <!-- Too broad! -->
```

### ✅ Document Why

**Add comments:**
```xml
<!-- Required to save screenshots to user-selected folder -->
<key>com.apple.security.files.user-selected.read-write</key>
<true/>
```

## Relation to Build Process

**In build-app.sh:**
```bash
# Sign the app (required for screen recording permissions)
echo "Signing app..."
codesign --force --deep --sign - \
    --entitlements "$CONTENTS/LiquidGlassShot.entitlements" \
    "$APP_BUNDLE"
```

**Without this step:**
- App runs but permissions don't work
- Screen Recording permission cannot be granted
- Sandbox not enforced

## Resources

**Apple Documentation:**
- [Entitlements](https://developer.apple.com/documentation/bundleresources/entitlements)
- [App Sandbox](https://developer.apple.com/documentation/security/app_sandbox)
- [Code Signing](https://developer.apple.com/library/archive/documentation/Security/Conceptual/CodeSigningGuide/)

**Common entitlements:**
- [Entitlement Key Reference](https://developer.apple.com/documentation/bundleresources/entitlements)
