// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "StandUpIsland",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "StandUpIslandCore", targets: ["StandUpIslandCore"]),
        .executable(name: "StandUpIsland", targets: ["StandUpIsland"])
    ],
    targets: [
        .target(name: "StandUpIslandCore"),
        .executableTarget(
            name: "StandUpIsland",
            dependencies: ["StandUpIslandCore"]
        ),
        .testTarget(
            name: "StandUpIslandCoreTests",
            dependencies: ["StandUpIslandCore"]
        )
    ],
    swiftLanguageModes: [.v5]
)
