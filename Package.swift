// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "DiaryCore",
    platforms: [
        .macOS(.v13),
    ],
    products: [
        .library(name: "DiaryCore", targets: ["DiaryCore"]),
    ],
    targets: [
        .target(
            name: "DiaryCore",
            path: "SimbirSoftDiary/SimbirSoftDiary/Core"
        ),
        .testTarget(
            name: "DiaryCoreTests",
            dependencies: ["DiaryCore"],
            path: "SimbirSoftDiary/DiaryCoreTests"
        ),
    ]
)
