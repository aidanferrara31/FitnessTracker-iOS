// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "FitnessTracker",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "FitnessTracker",
            targets: ["FitnessTracker"]),
    ],
    dependencies: [
        // Add future dependencies here
    ],
    targets: [
        .target(
            name: "FitnessTracker",
            dependencies: []),
        .testTarget(
            name: "FitnessTrackerTests",
            dependencies: ["FitnessTracker"]),
    ]
)
