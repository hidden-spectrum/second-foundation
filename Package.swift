// swift-tools-version: 6.4

import PackageDescription


let package = Package(
    name: "SecondFoundation",
    platforms: [.macOS(.v13), .iOS(.v16), .tvOS(.v16)],
    products: [
        .library(
            name: "SecondFoundation",
            targets: ["SecondFoundation"]
        )
    ],
    targets: [
        .target(
            name: "SecondFoundation"
        ),
        .testTarget(
            name: "SecondFoundationTests",
            dependencies: ["SecondFoundation"],
            resources: [.process("Assets")]
        )
    ]
)
