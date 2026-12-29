// swift-tools-version:6.1

import PackageDescription

let package = Package(
    name: "ANGLE",
    platforms: [
        .iOS(.v16),
        .macCatalyst(.v16),
        .tvOS(.v16),
        .macOS(.v13),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "ANGLE", targets: [
            "libGLESv2",
            "libEGL",
        ]),
    ],
    targets: [
        .binaryTarget(
            name: "libGLESv2",
            url: "https://github.com/celestiamobile/angle-apple/releases/download/1.1.66/libGLESv2.xcframework.zip",
            checksum: "ce9f2562990b15e47d9bebb65044459bb2dda80e786b224dd7df03bd345681da"
        ),
        .binaryTarget(
            name: "libEGL",
            url: "https://github.com/celestiamobile/angle-apple/releases/download/1.1.66/libEGL.xcframework.zip",
            checksum: "9c94a1f26be10c699ec3425c7500f5b3ac341e33a1e050e41ba7e2753ebbdf24"
        ),
    ]
)
