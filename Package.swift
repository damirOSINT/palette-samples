// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "MargyUI",
  platforms: [.iOS("26.0"), .macOS(.v13)],
  products: [.library(name: "MargyUI", targets: ["MargyUI"])],
  targets: [
    .target(
      name: "MargyUI", path: ".",
      exclude: ["Tests", "Support", "Host", "README.md", "LICENSE",
                "ADDITIONAL-TERMS.md", "LICENSE-Apache-2.0"],
      sources: ["Model", "Views"], resources: [.process("Preview")]
    ),
    .testTarget(name: "PreviewTests", dependencies: ["MargyUI"], path: "Tests"),
  ],
  swiftLanguageModes: [.v5]
)
