// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "HoaxCleaner",
    platforms: [.macOS(.v13)],
    products: [.executable(name: "HoaxCleaner", targets: ["HoaxCleaner"])],
    targets: [
        .target(name: "HoaxCleanerCore"),
        .executableTarget(name: "HoaxCleaner", dependencies: ["HoaxCleanerCore"]),
        .testTarget(name: "HoaxCleanerCoreTests", dependencies: ["HoaxCleanerCore"], resources: [.copy("Fixtures")]),
    ],
    swiftLanguageModes: [.v5]
)
