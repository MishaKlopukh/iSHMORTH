// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Shmorth",
    platforms: [
        .iOS(.v16),
        .macCatalyst(.v16)
    ],
    products: [
        .library(
            name: "Shmorth",
            targets: ["Shmorth"]
        )
    ],
    targets: [
        .target(
            name: "CShmorth",
            path: "shmorth/src",
            exclude: [
                "shmain.c",
                "shmucc.c",
                "shmodules",
                "modules/system.c",
                "modules/dl.c"
            ],
            publicHeadersPath: ".",
            cSettings: [
                .headerSearchPath(".")
            ]
        ),
        .target(
            name: "CShmorthBridge",
            dependencies: ["CShmorth"],
            path: "CShmorthBridge",
            publicHeadersPath: "include"
        ),
        .target(
            name: "Shmorth",
            dependencies: ["CShmorth", "CShmorthBridge"],
            path: "ShmorthKit"
        )
    ],
    swiftLanguageVersions: [.v6]
)
