// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MIDIArchivistCore",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "MIDIArchivistCore", targets: ["MIDIArchivistCore"]),
    ],
    targets: [
        .target(name: "MIDIArchivistCore"),
        .testTarget(name: "MIDIArchivistCoreTests", dependencies: ["MIDIArchivistCore"]),
    ]
)
