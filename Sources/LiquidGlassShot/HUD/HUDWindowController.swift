
import Cocoa
import SwiftUI

class HUDWindowController: NSWindowController {
    convenience init(image: CGImage?, status: String) {
        let hudView = HUDView(image: image, status: status)
        let hostingController = NSHostingController(rootView: hudView)
        
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 300, height: 80),
            styleMask: [.nonactivatingPanel, .borderless], // Borderless for HUD look
            backing: .buffered,
            defer: false
        )
        
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false // Shadow handled by view
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentViewController = hostingController
        
        self.init(window: panel)
        
        // Center horizontally, bottom of screen
        if let screen = NSScreen.main {
            let screenRect = screen.visibleFrame
            let x = screenRect.midX - (panel.frame.width / 2)
            let y = screenRect.minY + 50 // 50px from bottom
            panel.setFrameOrigin(NSPoint(x: x, y: y))
        }
    }
    
    func show() {
        window?.orderFront(nil)
        
        // Auto-dismiss after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.close()
        }
    }
}
