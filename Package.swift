// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "THLTVTopShelf",
    platforms: [
        .tvOS(.v16)
    ],
    products: [
        .library(
            name: "THLTVTopShelf",
            targets: ["THLTVTopShelf"]
        )
    ],
    targets: [
        .target(
            name: "THLTVTopShelf",
            path: "Sources/THLTVTopShelf",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "THLTVTopShelfTests",
            dependencies: ["THLTVTopShelf"],
            path: "Tests/THLTVTopShelfTests"
        )
    ]
)
