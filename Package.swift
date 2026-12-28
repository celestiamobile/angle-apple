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
            url: "https://github.com/celestiamobile/angle-apple/releases/download/1.1.56/libGLESv2.xcframework.zip",
            checksum: "1faa65ebecc96eeff0594d338b21e32d989d2134a5ebcca7eac5b4c8820ad5cc"
        ),
        .binaryTarget(
            name: "libEGL",
            url: "https://github.com/celestiamobile/angle-apple/releases/download/1.1.56/libEGL.xcframework.zip",
            checksum: "886b0b76fea486f403f5122da0b1f95415d5d900ac16bfee38819501c3fbb95f"
        ),
    ]
)
