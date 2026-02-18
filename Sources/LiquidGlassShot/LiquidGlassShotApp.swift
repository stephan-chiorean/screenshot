
import SwiftUI
import KeyboardShortcuts

struct LiquidGlassShotApp: App {
    @StateObject private var projectPathStore = ProjectPathStore()
    @StateObject private var screenshotCoordinator = ScreenshotCoordinator.shared

    init() {
        KeyboardShortcuts.onKeyUp(for: .captureScreenshot) {
            Task {
                await ScreenshotCoordinator.shared.capture()
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(projectPathStore)
                .environmentObject(screenshotCoordinator)
        }
        Settings {
            SettingsView()
                .environmentObject(projectPathStore)
        }
    }
}
