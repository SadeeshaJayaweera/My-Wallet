// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "WalletForecasting",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(name: "WalletForecasting", targets: ["WalletForecasting"])
    ],
    targets: [
        .target(name: "WalletForecasting"),
        .testTarget(
            name: "WalletForecastingTests",
            dependencies: ["WalletForecasting"]
        )
    ]
)
