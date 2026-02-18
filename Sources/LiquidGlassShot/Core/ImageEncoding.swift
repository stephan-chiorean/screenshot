
import CoreGraphics
import ImageIO
import Foundation
import UniformTypeIdentifiers

struct ImageEncoding {
    static func createPNGData(from image: CGImage) -> Data? {
        let options: [CFString: Any] = [:]
        let mutableData = NSMutableData()
        
        guard let destination = CGImageDestinationCreateWithData(mutableData, UTType.png.identifier as CFString, 1, nil) else {
            return nil
        }
        
        CGImageDestinationAddImage(destination, image, options as CFDictionary)
        
        if CGImageDestinationFinalize(destination) {
            return mutableData as Data
        }
        
        return nil
    }
}
