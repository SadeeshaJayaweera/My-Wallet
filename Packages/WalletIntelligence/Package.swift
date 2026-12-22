// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "WalletIntelligence",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "WalletIntelligence", targets: ["WalletIntelligence"])
    ],
    targets: [
        .target(name: "WalletIntelligence"),
        .testTarget(
            name: "WalletIntelligenceTests",
            dependencies: ["WalletIntelligence"]
        )
    ]
)
