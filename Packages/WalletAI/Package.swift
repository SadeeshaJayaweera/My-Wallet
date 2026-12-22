// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "WalletAI",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "WalletAI", targets: ["WalletAI"])
    ],
    targets: [
        .target(name: "WalletAI"),
        .testTarget(
            name: "WalletAITests",
            dependencies: ["WalletAI"]
        )
    ]
)
