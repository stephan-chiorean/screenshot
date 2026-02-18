# ImageEncoding

**File:** `Sources/LiquidGlassShot/Core/ImageEncoding.swift`

**Type:** Utility / Helper

## Purpose

Provides static utility functions for encoding and saving NSImage to disk in various formats (primarily PNG).

## Responsibilities

1. **Image Encoding** - Convert NSImage to PNG/JPEG/other formats
2. **File Writing** - Save encoded data to disk
3. **Format Handling** - Handle image format options (compression, quality, etc.)

## Interface

### Public Methods

```swift
static func savePNG(_ image: NSImage, to url: URL) throws
```

**Parameters:**
- `image`: NSImage to save
- `url`: Destination file URL

**Throws:** File system errors, encoding errors

**Returns:** Void (success) or throws

## Implementation Details

### PNG Encoding

```swift
static func savePNG(_ image: NSImage, to url: URL) throws {
    // 1. Get CGImage from NSImage
    guard let cgImage = image.cgImage(
        forProposedRect: nil,
        context: nil,
        hints: nil
    ) else {
        throw ImageEncodingError.cgImageCreationFailed
    }

    // 2. Create bitmap representation
    let bitmapRep = NSBitmapImageRep(cgImage: cgImage)

    // 3. Encode to PNG
    guard let pngData = bitmapRep.representation(
        using: .png,
        properties: [:]
    ) else {
        throw ImageEncodingError.pngEncodingFailed
    }

    // 4. Write to file
    try pngData.write(to: url, options: .atomic)
}
```

### Encoding Process

```
NSImage
  │
  ├─► Extract CGImage
  │   └─► Core bitmap representation
  │
  ├─► Create NSBitmapImageRep
  │   └─► Intermediate format for encoding
  │
  ├─► Encode to PNG format
  │   └─► Data blob (PNG file format)
  │
  └─► Write to disk
      └─► Atomic write (safe)
```

## Format Options

### PNG (Current)

**Properties:**
```swift
// No compression options passed (uses default)
properties: [:]
```

**Characteristics:**
- ✅ Lossless compression
- ✅ Supports transparency (alpha channel)
- ✅ Good for screenshots (sharp edges, text)
- ⚠️ Larger file size (~1-5 MB per screenshot at 2K resolution)

### JPEG (Possible Alternative)

```swift
static func saveJPEG(_ image: NSImage, to url: URL, quality: Double = 0.9) throws {
    let bitmapRep = NSBitmapImageRep(cgImage: cgImage)

    let jpegData = bitmapRep.representation(
        using: .jpeg,
        properties: [.compressionFactor: quality]
    )

    try jpegData.write(to: url, options: .atomic)
}
```

**Characteristics:**
- ✅ Smaller file size (~200-800 KB)
- ✅ Adjustable quality
- ❌ Lossy compression (artifacts)
- ❌ No transparency support

## File Writing Options

### Atomic Write

```swift
try data.write(to: url, options: .atomic)
```

**What it does:**
- Writes to temporary file first
- Moves (renames) to final location
- Prevents partial/corrupted files if write fails
- Slightly slower but safer

### Non-Atomic (Alternative)

```swift
try data.write(to: url, options: [])
```

**What it does:**
- Writes directly to destination
- Faster
- Risk of partial file if interrupted

**Current Choice:** Atomic (safety over speed)

## Error Handling

### Possible Errors

1. **CGImage Creation Failed**
   - NSImage has no valid image data
   - Rare (ScreenCaptureService always returns valid image)

2. **PNG Encoding Failed**
   - Image format incompatible
   - Out of memory (extremely rare)

3. **File Write Failed**
   - No write permission (shouldn't happen with security-scoped URL)
   - Disk full
   - Invalid file path

### Error Types

```swift
enum ImageEncodingError: Error {
    case cgImageCreationFailed
    case pngEncodingFailed
    case fileWriteFailed(URL, underlying: Error)
}
```

## Performance Considerations

### Encoding Speed

**Typical Screenshot (2560x1600):**
- CGImage extraction: ~10ms
- PNG encoding: ~50-100ms
- Disk write: ~20-50ms (SSD)

**Total:** ~80-160ms (not noticeable to user)

### Memory Usage

**During Encoding:**
1. NSImage in memory (~13 MB uncompressed, 2560x1600x4 bytes)
2. CGImage (shares memory with NSImage)
3. NSBitmapImageRep (separate ~13 MB)
4. PNG Data (~2-4 MB compressed)

**Peak:** ~30 MB (released after write completes)

### Thread Safety

- Pure static method (no shared state)
- Can be called from any thread
- File system operations are thread-safe

## Dependencies

### Framework Dependencies
- **AppKit** - NSImage, NSBitmapImageRep
- **CoreGraphics** - CGImage
- **Foundation** - Data, URL, file operations

### No External Dependencies
- Standard library only
- No third-party image processing libraries

## Usage Example

### From ScreenshotCoordinator

```swift
let image = try await service.captureMainDisplay()
let fileURL = targetURL.appendingPathComponent("screenshot.png")

try ImageEncoding.savePNG(image, to: fileURL)
```

### Error Handling

```swift
do {
    try ImageEncoding.savePNG(image, to: url)
    print("Screenshot saved successfully")
} catch {
    print("Failed to save screenshot: \(error)")
    // Show error to user
}
```

## Filename Generation

**Not Handled Here** - Filename generation is done in `ScreenshotCoordinator`

**Current Format:**
```swift
let filename = "Screenshot \(timestamp).png"
// Example: "Screenshot 2026-02-14 15-30-45.png"
```

**Why separate:**
- ImageEncoding is pure utility (no business logic)
- Filename format is domain logic (belongs in coordinator)

## Testing Considerations

### Unit Tests (Possible)

```swift
func testSavePNG() throws {
    // Create test image
    let image = NSImage(size: NSSize(width: 100, height: 100))

    // Create temp file URL
    let tempURL = FileManager.default.temporaryDirectory
        .appendingPathComponent("test.png")

    // Save
    try ImageEncoding.savePNG(image, to: tempURL)

    // Verify file exists and is valid PNG
    XCTAssertTrue(FileManager.default.fileExists(atPath: tempURL.path))

    // Verify can load back
    let loadedImage = NSImage(contentsOf: tempURL)
    XCTAssertNotNil(loadedImage)

    // Cleanup
    try? FileManager.default.removeItem(at: tempURL)
}
```

## Future Enhancements

1. **Format Selection** - Allow user to choose PNG/JPEG/TIFF
2. **Quality Settings** - Adjustable compression/quality
3. **Metadata** - Embed timestamp, display info, etc. in image metadata
4. **Batch Encoding** - Encode multiple images in parallel
5. **Background Encoding** - Offload encoding to background queue
6. **Progress Reporting** - For large images or batch operations
