// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "ShotTimecode",
    products: [.library(name: "ShotTimecode", targets: ["ShotTimecode"])],
    targets: [
        .target(name: "ShotTimecode"),
        .testTarget(name: "ShotTimecodeTests", dependencies: ["ShotTimecode"])
    ]
)
