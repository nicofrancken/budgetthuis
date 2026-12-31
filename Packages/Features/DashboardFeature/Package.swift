// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "DashboardFeature",
    defaultLocalization: "nl",
    platforms: [.iOS(.v26)],
    products: [
        // The Dashboard: its shell and its Sections. The app sees only `DashboardCoordinatorView` and its dependencies;
        // everything else is `internal` (ADR 0005).
        .library(name: "DashboardFeature", targets: ["DashboardFeature"]),
        // The canned backend the demo app runs against, until there is a real one.
        .library(name: "DashboardFeatureMocks", targets: ["DashboardFeatureMocks"]),
    ],
    dependencies: [
        .package(path: "../../Shared/DesignSystem"),
        .package(path: "../../Shared/Localization"),
        .package(path: "../../Shared/Navigation"),
        .package(path: "../../Shared/Networking"),
        .package(path: "../../Shared/Persistence"),
        .package(url: "https://github.com/Swinject/Swinject.git", from: "2.10.0"),
        .package(url: "https://github.com/modaal-agent/swift-sourcery-templates.git", from: "0.11.0"),
    ],
    targets: [
        .target(
            name: "DashboardFeature",
            dependencies: [
                .product(name: "DesignSystem", package: "DesignSystem"),
                .product(name: "Localization", package: "Localization"),
                .product(name: "Navigation", package: "Navigation"),
                .product(name: "NetworkingInterfaces", package: "Networking"),
                .product(name: "PersistenceInterface", package: "Persistence"),
                .product(name: "Swinject", package: "Swinject"),
            ],
            resources: [.process("Resources")]
        ),
        .target(name: "DashboardFeatureMocks"),
        .testTarget(
            name: "DashboardFeatureTests",
            dependencies: [
                "DashboardFeature",
                "DashboardFeatureMocks",
                .product(name: "NetworkingInterfaces", package: "Networking"),
                .product(name: "PersistenceInterface", package: "Persistence"),
                .product(name: "Swinject", package: "Swinject"),
            ],
            exclude: ["AutoMockable.stencil"],
            plugins: [
                .plugin(name: "SourcerySwiftCodegenPlugin", package: "swift-sourcery-templates"),
            ]
        ),
    ]
)
