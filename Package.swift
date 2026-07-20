// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StructuralBalanceKit",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "StructuralBalanceKit", targets: ["StructuralBalanceKit"]),
    ],
    targets: [
        .target(name: "StructuralBalanceKit"),
        .testTarget(name: "StructuralBalanceKitTests", dependencies: ["StructuralBalanceKit"]),
    ]
)
