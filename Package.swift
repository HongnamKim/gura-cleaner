// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GuraCleaner",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "GuraCleaner", targets: ["GuraCleaner"])],
    targets: [
        .target(name: "GuraCleanerCore"),
        .executableTarget(name: "GuraCleaner", dependencies: ["GuraCleanerCore"]),
        .testTarget(name: "GuraCleanerCoreTests", dependencies: ["GuraCleanerCore"], resources: [.copy("Fixtures")]),
    ],
    swiftLanguageModes: [.v5]
)
