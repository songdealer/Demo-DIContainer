// swift-tools-version: 5.9
//
//  Package.swift
//  DIContainer
//
//  Created by MinG._. on 6/25/26.
//

import PackageDescription

let package = Package(
    name: "DIContainer",
    platforms: [
        .iOS(.v13),
        .macOS(.v10_15),
    ],
    products: [
        .library(name: "DIContainer", targets: ["DIContainer"]),
    ],
    targets: [
        .target(name: "DIContainer"),
        .testTarget(name: "DIContainerTests", dependencies: ["DIContainer"]),
    ]
)
