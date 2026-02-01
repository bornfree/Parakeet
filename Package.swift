// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Parakeet",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/FluidInference/FluidAudioSwift.git", from: "0.9.0"),
    ],
    targets: [
        .executableTarget(
            name: "Parakeet",
            dependencies: [
                .product(name: "FluidAudio", package: "FluidAudioSwift"),
            ],
            path: "Sources/Parakeet"
        ),
    ]
)
