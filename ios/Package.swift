// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SuryaSiddhanta",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "SuryaSiddhantaCore",
            targets: ["SuryaSiddhantaCore"]
        )
    ],
    targets: [
        .target(
            name: "SuryaSiddhantaCore",
            path: "Sources/SuryaSiddhantaCore"
        ),
        .testTarget(
            name: "SuryaSiddhantaCoreTests",
            dependencies: ["SuryaSiddhantaCore"],
            path: "Tests/SuryaSiddhantaCoreTests"
        )
    ]
)
