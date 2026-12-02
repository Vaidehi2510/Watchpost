// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WatchpostCore",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "WatchpostCore", targets: ["WatchpostCore"])
    ],
    targets: [
        .target(name: "WatchpostCore"),
        .testTarget(name: "WatchpostCoreTests", dependencies: ["WatchpostCore"])
    ]
)
