// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "zzz",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "NanoCodeCore", targets: ["NanoCodeCore"]),
        .executable(name: "zzz", targets: ["zzz"]),
    ],
    targets: [
        .target(name: "NanoCodeCore"),
        .executableTarget(
            name: "zzz",
            dependencies: ["NanoCodeCore"]
        ),
        .testTarget(
            name: "NanoCodeCoreTests",
            dependencies: ["NanoCodeCore"]
        ),
    ]
)
