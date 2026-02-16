// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WGQuick",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "WGQuick",
            path: "Sources",
            exclude: ["AppIcon.icns"]
        )
    ]
)
