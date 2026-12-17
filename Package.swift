// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "cesko-cestovni-pas-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsCeskoCestovniPas", targets: ["PublicProjectsCeskoCestovniPas"]),
    ],
    targets: [
        .target(name: "PublicProjectsCeskoCestovniPas", path: "implementations/swift/Sources/PublicProjectsCeskoCestovniPas"),
        .testTarget(name: "PublicProjectsCeskoCestovniPasTests", dependencies: ["PublicProjectsCeskoCestovniPas"], path: "implementations/swift/Tests/PublicProjectsCeskoCestovniPasTests"),
    ]
)
