// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "WalletParser",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "WalletParser",
            targets: ["WalletParser"]
        )
    ],
    targets: [
        .target(
            name: "WalletParser"
        ),
        .testTarget(
            name: "WalletParserTests",
            dependencies: ["WalletParser"]
        )
    ]
)
