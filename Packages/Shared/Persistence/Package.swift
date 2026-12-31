// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Persistence",
    platforms: [.iOS(.v26)],
    products: [
        // What persistent storage is: the `PersistentStorage` protocol.
        .library(name: "PersistenceInterface", targets: ["PersistenceInterface"]),
        // The code that stores: `UserDefaultsPersistentStorage`.
        .library(name: "PersistenceImplementation", targets: ["PersistenceImplementation"]),
    ],
    targets: [
        .target(name: "PersistenceInterface"),
        .target(name: "PersistenceImplementation", dependencies: ["PersistenceInterface"]),
        .testTarget(
            name: "PersistenceImplementationTests",
            dependencies: ["PersistenceImplementation", "PersistenceInterface"]
        ),
    ]
)
