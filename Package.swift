// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClearMyiPhone",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "ClearMyiPhoneCore",
            targets: ["ClearMyiPhoneCore"]
        )
    ],
    targets: [
        .target(
            name: "ClearMyiPhoneCore",
            path: "Sources/ClearMyiPhoneCore"
        ),
        .testTarget(
            name: "ClearMyiPhoneCoreTests",
            dependencies: ["ClearMyiPhoneCore"],
            path: "Tests/ClearMyiPhoneCoreTests"
        )
    ]
)
