
import Foundation
import SwiftUI
import CoreGraphics

class ScreenshotCoordinator: ObservableObject {
    @Published var isCapturing = false
    @Published var lastCapturedImage: CGImage?

    private let screenCaptureService = ScreenCaptureService()
    // We need reference to store, passed via environment or init.
    // For simplicity, let's assume it's passed or accessed via singleton/environment.
    // Ideally user taps button in UI which calls this.
    // But for global shortcut, we need access to the store.
    // Let's make ProjectPathStore a singleton or inject it.
    // I'll inject it into capture method or use a shared instance if needed.
    // For now, I'll pass it to capture().


    static let shared = ScreenshotCoordinator()

    @MainActor
    func capture() async {
        guard let url = ProjectPathStore().targetProjectPath else {
             print("No target path set")
             return
        }

        isCapturing = true
        defer { isCapturing = false }

        do {
            // Delay slightly to let UI update if needed
            try await Task.sleep(nanoseconds: 200_000_000)

            let image = try await screenCaptureService.captureMainDisplay()
            lastCapturedImage = image

            if let data = ImageEncoding.createPNGData(from: image) {
                let filename = "Screenshot \(Date().formatted(date: .numeric, time: .standard)).png".replacingOccurrences(of: ":", with: "-").replacingOccurrences(of: "/", with: "-")
                let fileURL = url.appendingPathComponent(filename)

                try data.write(to: fileURL)
                print("Saved to \(fileURL.path)")

                // Show HUD
                let hud = HUDWindowController(image: image, status: "Saved to \(url.lastPathComponent)")
                hud.show()
            }
        } catch {
            print("Capture failed: \(error)")
            let hud = HUDWindowController(image: nil, status: "Capture failed")
            hud.show()
        }
    }
}
