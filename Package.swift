
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LiquidGlassShot",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "LiquidGlassShot", targets: ["LiquidGlassShot"])
    ],
    dependencies: [
        .package(url: "https://github.com/sindresorhus/KeyboardShortcuts", from: "1.14.0")
    ],
    targets: [
        .executableTarget(
            name: "LiquidGlassShot",
            dependencies: ["KeyboardShortcuts"],
            path: "Sources/LiquidGlassShot"
        )
    ]
)
