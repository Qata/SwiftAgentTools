// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwiftAgentTools",
    platforms: [
        .iOS(.v14),        // Support iOS 14+
        .macOS(.v12),      // Future macOS support
//        .tvOS(.v14),       // Future tvOS support
//        .watchOS(.v7)      // Future watchOS support
    ],
    products: [
        .library(
            name: "SwiftAgentTools",
            targets: ["SwiftAgentTools"]
        ),
    ],
    dependencies: [
        // No external dependencies for zero-config approach
    ],
    targets: [
        .target(
            name: "SwiftAgentTools",
            dependencies: []
        ),
        .testTarget(
            name: "SwiftAgentToolsTests",
            dependencies: ["SwiftAgentTools"]
        ),
    ]
)
