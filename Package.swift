// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ceeK-Solar",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Solar", targets: ["Solar"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/angle", branch: "main"),
        .package(url: "https://github.com/rule-codes/calendar", branch: "main", traits: ["Gregorian"]),
        .package(url: "https://github.com/rule-codes/sun", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
    ],
    targets: [
        .target(
            name: "Solar",
            dependencies: [
                .product(name: "Angle", package: "angle"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "Sun", package: "sun"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time"),
                .product(name: "Time Foundation Integration", package: "time"),
            ],
            path: "Solar",
            exclude: ["Info.plist"]
        ),
        .testTarget(
            name: "SolarTests",
            dependencies: [.target(name: "Solar")],
            path: "SolarTests",
            exclude: ["Info.plist"],
            resources: [.copy("CorrectResults.json")]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
