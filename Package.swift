// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "attaswift-BigInt",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "BigInt", targets: ["BigInt"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/integer", branch: "main")
    ],
    targets: [
        .target(
            name: "BigInt",
            dependencies: [
                .product(name: "Integer", package: "integer")
            ],
            path: "Sources"
        ),
        .testTarget(
            name: "BigIntTests",
            dependencies: [
                .target(name: "BigInt")
            ],
            path: "Tests/BigIntTests"
        ),
        .testTarget(
            name: "BigInt Fork Tests",
            dependencies: [
                .target(name: "BigInt")
            ],
            path: "Fork Tests"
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
