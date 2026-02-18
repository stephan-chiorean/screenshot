# LiquidGlassShot

A simple macOS screenshot utility that saves captures directly to a chosen project folder.

## How to Run (Directly in Xcode)

The easiest way to run the app is to open the folder as a Swift Package in Xcode:

1.  **Open Folder**: Double-click the `Package.swift` file or open this `Screenshot` folder in Xcode.
2.  **Wait for Resolution**: Xcode will resolve the dependencies (Swift Package Manager).
3.  **Run**: Select the specialized scheme (usually looks like a executable icon) and press Play (Cmd+R).
4.  **Permissions**:
    - Build might succeed, but running might require signing.
    - If Xcode complains about signing, go to the project settings by clicking the blue icon in the navigator, select the target, and under "Signing & Capabilities", enable "Automatically manage signing" and select your Team.
    - Ensure **App Sandbox** is enabled and **File Access: User Selected File** is set to Read/Write.

## How to Create a Full `.xcodeproj` (Recommended for long-term dev)

If you prefer a traditional `.xcodeproj`:

1.  Open Xcode -> File -> New -> Project -> App.
2.  Name it `LiquidGlassShot`.
3.  Save it *outside* this folder, then copy/drag the files from `Sources/LiquidGlassShot` into your new project's main group.
4.  Delete the default `ContentView.swift` and `LiquidGlassShotApp.swift` created by Xcode.
5.  Add Package Dependency: `https://github.com/sindresorhus/KeyboardShortcuts`.
6.  Add Capabilities: App Sandbox (File Access: Read/Write for User Selected File).

## Usage

1.  **Launch App**: It will ask for Screen Recording permissions (system prompt). Allow it.
2.  **Settings**: Press `Cmd+,` or use the button in the main window to open Settings.
3.  **Set Target Path**: Choose the folder where you want screenshots to be saved. This is **required**.
4.  **Set Shortcut**: Record a global shortcut (e.g., `Cmd+Shift+5` or similar).
5.  **Capture**: Press your shortcut or use the "Capture Now" button.
6.  **Verify**: Check the target folder for your new screenshot!
