// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Networking",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        // What an HTTP call is: requests, responses, errors, and the protocols that send them.
        .library(
            name: "NetworkingInterfaces",
            targets: ["NetworkingInterfaces"]
        ),
        // The code that sends them: URLSession, retrying, bearer authorization.
        .library(
            name: "NetworkingImplementation",
            targets: ["NetworkingImplementation"]
        ),
    ],
    targets: [
        .target(
            name: "NetworkingInterfaces",
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .target(
            name: "NetworkingImplementation",
            dependencies: ["NetworkingInterfaces"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
        .testTarget(
            name: "NetworkingImplementationTests",
            dependencies: ["NetworkingImplementation", "NetworkingInterfaces"],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
