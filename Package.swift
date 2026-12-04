// swift-tools-version: 6.0
import PackageDescription
let package = Package(
    name: "MeCash",
    defaultLocalization: "en",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "MeCash", targets: ["MeCash"])],
    targets: [
        .executableTarget(name: "MeCash", path: "Sources/IncomeLens", resources: [.process("Resources")]),
        .testTarget(name: "MeCashTests", dependencies: ["MeCash"])
    ]
)
