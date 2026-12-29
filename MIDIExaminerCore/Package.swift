// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MIDIExaminerCore",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "MIDIExaminerCore", targets: ["MIDIExaminerCore"]),
    ],
    targets: [
        .target(name: "MIDIExaminerCore", resources: [.process("Resources")]),
        .testTarget(name: "MIDIExaminerCoreTests", dependencies: ["MIDIExaminerCore"]),
    ]
)
