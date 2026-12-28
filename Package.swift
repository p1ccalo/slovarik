// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "hello-ios",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        // An xtool project should contain exactly one library product,
        // representing the main app.
        .library(
            name: "hello_ios",
            targets: ["hello_ios"]
        ),
    ],
    targets: [
        .target(
            name: "hello_ios"
        ),
    ]
)
