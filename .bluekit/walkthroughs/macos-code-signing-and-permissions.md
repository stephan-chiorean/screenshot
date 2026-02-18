---
id: macos-code-signing-and-permissions
alias: macOS Code Signing and Permissions System
type: walkthrough
is_base: false
version: 1
tags:
  - macos
  - code-signing
  - permissions
description: Comprehensive guide to how macOS identifies apps for TCC permissions, why adhoc signing breaks permission persistence, and how Apple Development certificates provide stable identity
complexity: comprehensive
format: guide
---
# macOS Code Signing and Permissions System

## Overview

This walkthrough explains the deep mechanics of how macOS identifies applications for permission grants, particularly Screen Recording permissions. Understanding this system is critical when building apps that require sensitive permissions like screen capture, as improper code signing will cause macOS to repeatedly prompt for permissions on every rebuild.

## The Problem We Solved

**Symptom**: After granting Screen Recording permission to LiquidGlassShot, rebuilding the app (`./build-app.sh`) caused macOS to:
1. Forget the permission grant
2. Re-prompt for Screen Recording access
3. Block keyboard shortcuts with system audio
4. Make the app essentially unusable for development

**Root Cause**: Ad-hoc code signing generates a new identity hash with every build, causing macOS to treat each rebuild as a completely different application.

**Solution**: Use an Apple Development certificate to provide a stable signing identity that persists across rebuilds.

## How macOS Identifies Applications

macOS doesn't just use the bundle ID or file path to identify apps. It uses a **three-part identity**:

### 1. Bundle Identifier
Defined in `Info.plist`:
```xml
<key>CFBundleIdentifier</key>
<string>com.liquidglassshot.app</string>
```

This is the "name" of your app in Apple's ecosystem.

### 2. Bundle Path
The physical location of the `.app` bundle:
```
/Users/stephanchiorean/Documents/projects/Screenshot/LiquidGlassShot.app
```

macOS tracks this exact path. Moving the app breaks the permission link.

### 3. Code Signature Hash (CDHash)
The cryptographic hash of the code directory:
```
CDHash=8dddcfbb1b589435194f3ef9f16333d743acec30
```

**This is the critical piece.** macOS uses this hash as part of the app's identity in its TCC (Transparency, Consent, and Control) database.

## The TCC Permission Database

### What is TCC?

TCC is macOS's permission management system. It controls access to:
- Screen Recording
- Camera
- Microphone
- Accessibility
- Files and folders
- Contacts
- Photos
- And many more

### Where Permissions are Stored

Permissions are stored in an SQLite database:
```
~/Library/Application Support/com.apple.TCC/TCC.db
```

Each entry records:
- **Service**: Which permission (e.g., `kTCCServiceScreenCapture`)
- **Client**: The app requesting access (bundle ID + CDHash)
- **Allowed**: Whether permission was granted (0 or 1)
- **Prompt Count**: How many times the user was asked

### How TCC Identifies Apps

When you grant Screen Recording permission to an app, TCC stores:
```
Bundle ID: com.liquidglassshot.app
+ CDHash: 8dddcfbb1b589435194f3ef9f16333d743acec30
+ Path: /Users/.../Screenshot/LiquidGlassShot.app
= Unique Identity
```

**If any of these change, macOS treats it as a different app.**

## Code Signing Fundamentals

### What is Code Signing?

Code signing is a cryptographic process that:
1. Hashes every file in your app bundle
2. Creates a "code directory" with all these hashes
3. Signs this directory with a private key
4. Embeds the signature in the `.app` bundle

### Why Code Signing Exists

**Security**: Ensures the app:
- Hasn't been tampered with since signing
- Comes from a known developer
- Hasn't had malicious code injected

**Identity**: Provides a stable identity for:
- Permission grants (TCC)
- Keychain access
- iCloud entitlements
- App Sandbox boundaries

### Components of a Signature

#### Code Directory Hash (CDHash)
A SHA-256 hash of all the files in your app:
```bash
codesign -dvvv LiquidGlassShot.app 2>&1 | grep CDHash
# CDHash=8dddcfbb1b589435194f3ef9f16333d743acec30
```

#### Signing Identity
Who signed the app:
```bash
codesign -dvvv LiquidGlassShot.app 2>&1 | grep Authority
# Authority=Apple Development: stephan.chiorean@yahoo.com
```

#### Team Identifier
Your Apple Developer Team ID:
```bash
codesign -dvvv LiquidGlassShot.app 2>&1 | grep TeamIdentifier
# TeamIdentifier=7M63Q83KS7
```

## Ad-hoc Signing vs. Developer Certificate

### Ad-hoc Signing

**Command:**
```bash
codesign --sign - LiquidGlassShot.app
```

The `-` means "sign without a certificate" (ad-hoc).

**What Happens:**
1. macOS creates a code directory hash from your app's files
2. Signs it with a temporary, local-only key
3. Embeds the signature in the bundle

**Output:**
```
Signature=adhoc
CDHash=8dddcfbb1b589435194f3ef9f16333d743acec30
TeamIdentifier=not set
```

**The Problem:**
Every time you rebuild:
1. Files change (even slightly)
2. Code directory hash changes
3. **New CDHash is generated**
4. macOS sees a different app
5. TCC permission link breaks

### Why CDHash Changes with Ad-hoc

Ad-hoc signing has **no stable identity**. The signature is purely based on:
- File contents
- File timestamps
- Executable binary

Even if your source code is identical, a fresh `swift build` will:
- Recompile the binary
- Generate different machine code (compiler variations)
- Produce different timestamps
- Result in a **different CDHash**

### Developer Certificate Signing

**Command:**
```bash
codesign --sign "Apple Development: stephan.chiorean@yahoo.com (844LJDT2CC)" LiquidGlassShot.app
```

**What Happens:**
1. macOS creates a code directory hash
2. Signs it with your **Apple-issued private key**
3. Embeds your certificate chain
4. Associates with your **Team Identifier**

**Output:**
```
Signature size=4800
Authority=Apple Development: stephan.chiorean@yahoo.com (844LJDT2CC)
Authority=Apple Worldwide Developer Relations Certification Authority
Authority=Apple Root CA
TeamIdentifier=7M63Q83KS7
CDHash=f3a8d9c1b4e5f2a1c8d9e3f4a1b2c3d4e5f6a7b8
```

**The Key Difference:**
Even when you rebuild:
1. Files change
2. Code directory hash changes
3. **But the signing identity stays the same**
4. TeamIdentifier stays constant (7M63Q83KS7)
5. Certificate chain stays the same
6. macOS recognizes it as the **same developer's app**
7. TCC permission persists

### How macOS Recognizes "Same App"

With a Developer Certificate, macOS uses:
```
Bundle ID: com.liquidglassshot.app
+ TeamIdentifier: 7M63Q83KS7
+ Signing Certificate: Apple Development (same developer)
= Stable Identity
```

The **exact CDHash can change**, but the **developer identity remains constant**.

## Entitlements and Permissions

### What are Entitlements?

Entitlements declare what your app can do:

**LiquidGlassShot.entitlements:**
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

### Key Entitlements

#### App Sandbox
```xml
<key>com.apple.security.app-sandbox</key>
<true/>
```

Enables sandboxing:
- Restricts file system access
- Requires explicit entitlements for capabilities
- Needed for Mac App Store

#### User-Selected File Access
```xml
<key>com.apple.security.files.user-selected.read-write</key>
<true/>
```

Allows read/write access to user-selected folders (via `NSOpenPanel`).

### Entitlements in Code Signature

Entitlements are **embedded in the code signature**:
```bash
codesign -d --entitlements :- LiquidGlassShot.app
```

They're cryptographically bound to the app, preventing tampering.

## The Build Process

### What build-app.sh Does

**Original (Broken) Version:**
```bash
#!/bin/bash
# Build executable
swift build -c release

# Create app bundle structure
mkdir -p LiquidGlassShot.app/Contents/MacOS
mkdir -p LiquidGlassShot.app/Contents/Resources

# Copy files
cp .build/release/LiquidGlassShot LiquidGlassShot.app/Contents/MacOS/
cp Sources/LiquidGlassShot/Info.plist LiquidGlassShot.app/Contents/Info.plist

# Ad-hoc sign (THIS WAS THE PROBLEM)
codesign --force --deep --sign - --entitlements LiquidGlassShot.entitlements LiquidGlassShot.app
```

**Fixed Version:**
```bash
# Sign with Developer Certificate (STABLE IDENTITY)
SIGNING_IDENTITY="Apple Development: stephan.chiorean@yahoo.com (844LJDT2CC)"
codesign --force --deep --sign "$SIGNING_IDENTITY" --entitlements LiquidGlassShot.entitlements LiquidGlassShot.app
```

### Code Signing Flags

#### `--force`
Replace existing signature if present.

#### `--deep`
Sign nested code (frameworks, plugins, helper tools).

**Warning**: Apple discourages `--deep` for modern apps. Prefer signing each component individually. For simple apps like LiquidGlassShot, it's fine.

#### `--sign <identity>`
- `-` = ad-hoc (no certificate)
- `"Apple Development: name@email.com"` = Developer Certificate
- `"Developer ID Application: Company"` = Distribution certificate

#### `--entitlements <file>`
Embed the entitlements plist in the signature.

## Permission Checking in Code

### The Wrong Way (Original)

```swift
func captureMainDisplay() async throws -> CGImage {
    // Directly try to capture - triggers prompt every time
    let content = try await SCShareableContent.current
    // ...
}
```

### The Right Way (Fixed)

```swift
func captureMainDisplay() async throws -> CGImage {
    // Check if permission is already granted
    if !CGPreflightScreenCaptureAccess() {
        // Request permission
        CGRequestScreenCaptureAccess()
        
        // Check again after request
        if !CGPreflightScreenCaptureAccess() {
            throw NSError(
                domain: "ScreenCaptureService",
                code: 3,
                userInfo: [NSLocalizedDescriptionKey: "Screen Recording permission denied"]
            )
        }
    }
    
    // Now safe to capture
    let content = try await SCShareableContent.current
    // ...
}
```

### Permission Checking APIs

#### `CGPreflightScreenCaptureAccess()`
**Returns**: `Bool`
- `true` = Permission already granted
- `false` = Permission not granted

**Does NOT prompt** the user. Just checks current status.

#### `CGRequestScreenCaptureAccess()`
**Returns**: `Bool` (but often not immediately useful)
- Shows the system permission dialog
- User clicks Allow or Deny
- Return value indicates immediate status, but actual permission grant may require app restart

**Best Practice**: Always call `CGPreflightScreenCaptureAccess()` after requesting to verify the result.

### Why Check First?

If you don't check and just try to capture:
1. macOS always shows the permission dialog
2. Even if permission was already granted
3. Confuses users ("Why does it keep asking?")
4. Degrades user experience

## Finding Your Signing Identity

### List Available Certificates

```bash
security find-identity -v -p codesigning
```

**Output:**
```
1) 6B0835E182627A857BFAD4232223E4B0DCD4FC62 "Apple Development: stephan.chiorean@yahoo.com (844LJDT2CC)"
2) A1B2C3D4E5F6... "Developer ID Application: Company Name (TEAM123)"
```

### Certificate Types

#### Apple Development
- For development and testing
- Works on your machines and registered devices
- Created automatically with Xcode or developer account
- **Use this for LiquidGlassShot development**

#### Developer ID Application
- For distribution outside Mac App Store
- Notarization required for Gatekeeper
- Users can download and run directly
- **Use this for releasing to users**

#### Mac App Store
- For Mac App Store distribution only
- Strictest sandboxing requirements
- Apple's review process

### Getting a Certificate

If you don't have one:

1. **Sign up for Apple Developer Program** ($99/year)
2. **In Xcode**: Xcode → Settings → Accounts → Add Apple ID
3. **Automatic**: Xcode creates "Apple Development" certificate
4. **Verify**: `security find-identity -v -p codesigning`

## Verifying Signatures

### Check Basic Signature

```bash
codesign -dvvv LiquidGlassShot.app
```

**Look for:**
```
Authority=Apple Development: stephan.chiorean@yahoo.com (844LJDT2CC)
TeamIdentifier=7M63Q83KS7
CDHash=f3a8d9c1b4e5f2a1c8d9e3f4a1b2c3d4e5f6a7b8
```

**Red flags (ad-hoc):**
```
Signature=adhoc
TeamIdentifier=not set
```

### Verify Signature Validity

```bash
codesign --verify --deep --strict --verbose=2 LiquidGlassShot.app
```

**Success:**
```
LiquidGlassShot.app: valid on disk
LiquidGlassShot.app: satisfies its Designated Requirement
```

**Failure:**
```
LiquidGlassShot.app: code object is not signed at all
```

### Check Entitlements

```bash
codesign -d --entitlements :- LiquidGlassShot.app
```

**Should show:**
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "https://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key>
    <true/>
    <key>com.apple.security.files.user-selected.read-write</key>
    <true/>
</dict>
</plist>
```

### Extract CDHash

```bash
codesign -dvvv LiquidGlassShot.app 2>&1 | grep CDHash
```

**Use this to track if signature changes between builds.**

With ad-hoc: Changes every build.
With Developer Certificate: May change, but identity (Team ID) stays constant.

## Testing Permission Persistence

### The Test Flow

1. **Build with proper signing:**
   ```bash
   ./build-app.sh
   ```

2. **Verify signature:**
   ```bash
   codesign -dvvv LiquidGlassShot.app 2>&1 | grep -E "Authority|TeamIdentifier"
   ```

3. **Reset permissions (clean slate):**
   ```bash
   tccutil reset ScreenCapture
   ```

4. **Launch app:**
   ```bash
   open LiquidGlassShot.app
   ```

5. **Grant permission when prompted**

6. **Verify in System Settings:**
   - Privacy & Security → Screen Recording
   - LiquidGlassShot should appear
   - Toggle should be ON

7. **Test screenshot capture:**
   - Press Cmd+Shift+6
   - Should work without prompt

8. **THE KEY TEST - Rebuild:**
   ```bash
   ./build-app.sh
   ```

9. **Launch rebuilt app:**
   ```bash
   open LiquidGlassShot.app
   ```

10. **Test screenshot again:**
    - Press Cmd+Shift+6
    - **Should work WITHOUT re-prompting**
    - If it re-prompts → signature not stable

### Expected Results

**With ad-hoc signing:**
- Step 10 FAILS: Re-prompts for permission
- System Settings shows new entry or old entry disappears

**With Developer Certificate:**
- Step 10 SUCCEEDS: Works immediately
- No prompt
- Permission persists

## Troubleshooting

### Permission Prompt Every Rebuild

**Symptom**: Every `./build-app.sh` requires re-granting Screen Recording permission.

**Diagnosis**:
```bash
codesign -dvvv LiquidGlassShot.app 2>&1 | grep Signature
```

If shows `Signature=adhoc` → Using ad-hoc signing.

**Fix**: Update `build-app.sh` to use Developer Certificate:
```bash
SIGNING_IDENTITY="Apple Development: your.email@example.com (XXXXXXXXXX)"
codesign --force --deep --sign "$SIGNING_IDENTITY" --entitlements ... LiquidGlassShot.app
```

### No Signing Identities Found

**Symptom**: 
```bash
security find-identity -v -p codesigning
# 0 valid identities found
```

**Fix**:
1. Join Apple Developer Program ($99/year)
2. Open Xcode → Settings → Accounts
3. Add Apple ID
4. Xcode creates development certificate automatically
5. Verify: `security find-identity -v -p codesigning`

### Multiple Entries in System Settings

**Symptom**: System Settings shows multiple LiquidGlassShot entries.

**Cause**: Different builds with different signatures.

**Fix**:
1. Remove all entries manually (click `-` button)
2. Clean builds: `rm -rf LiquidGlassShot.app`
3. Rebuild with stable signing: `./build-app.sh`
4. Launch and grant once: `open LiquidGlassShot.app`

### Permission Granted but Capture Still Fails

**Symptom**: System Settings shows ON, but screenshot capture throws error.

**Diagnosis**:
1. **Check running app path:**
   ```bash
   ps aux | grep LiquidGlassShot
   ```
   
   Path should match System Settings path.

2. **Check permission was granted to correct app:**
   - System Settings path: `/Users/.../Screenshot/LiquidGlassShot.app`
   - Running app path: Should be identical

**Fix**:
- Quit app completely: `killall LiquidGlassShot`
- Remove from System Settings
- Launch correct app: `open ./LiquidGlassShot.app`

### Keyboard Shortcut Blocked

**Symptom**: Press Cmd+Shift+6, hear system "denied" sound, nothing happens.

**Cause**: Screen Recording permission not granted or not recognized.

**Diagnosis**:
1. Check System Settings → Screen Recording
2. Verify LiquidGlassShot is listed and ON
3. Check code: Is `CGPreflightScreenCaptureAccess()` being called?

**Fix**:
1. Ensure proper permission checking in code (see "Permission Checking in Code")
2. Verify signature is stable (Developer Certificate, not ad-hoc)
3. Grant permission if needed

## Summary

### Key Concepts

1. **macOS identifies apps by**: Bundle ID + Path + Code Signature (CDHash/Team ID)

2. **Ad-hoc signing**: No stable identity, CDHash changes every build, breaks TCC permissions

3. **Developer Certificate**: Stable identity via Team Identifier, permissions persist across rebuilds

4. **TCC Database**: Stores permissions by app identity, requires stable signature

5. **Permission Checking**: Always check with `CGPreflightScreenCaptureAccess()` before requesting

### The Fix Applied

**Before:**
```bash
codesign --sign - ...  # Ad-hoc = new identity every build
```

**After:**
```bash
codesign --sign "Apple Development: stephan.chiorean@yahoo.com (844LJDT2CC)" ...
# Stable identity = permissions persist
```

### Verification Commands

```bash
# Check signing identity
codesign -dvvv LiquidGlassShot.app 2>&1 | grep -E "Authority|TeamIdentifier"

# Verify signature validity
codesign --verify --deep --strict --verbose=2 LiquidGlassShot.app

# Check entitlements
codesign -d --entitlements :- LiquidGlassShot.app

# List available certificates
security find-identity -v -p codesigning
```

### Development Workflow

```bash
# 1. Build (signature stable with Developer Cert)
./build-app.sh

# 2. Launch
open LiquidGlassShot.app

# 3. Grant permission (only needed ONCE)
# Click Allow when prompted

# 4. Make code changes
# Edit Swift files...

# 5. Rebuild
./build-app.sh

# 6. Launch
open LiquidGlassShot.app

# 7. Test - NO PERMISSION PROMPT
# Press Cmd+Shift+6 - just works!
```

This workflow is now sustainable for development because the signing identity remains constant, and macOS recognizes each rebuild as the same app.
