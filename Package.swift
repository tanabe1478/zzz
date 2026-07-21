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
    dependencies: [
        .package(
            url: "https://github.com/swift-server/async-http-client.git",
            from: "1.30.0"
        ),
    ],
    targets: [
        .target(
            name: "NanoCodeCore",
            dependencies: [
                .product(name: "AsyncHTTPClient", package: "async-http-client"),
            ]
        ),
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
