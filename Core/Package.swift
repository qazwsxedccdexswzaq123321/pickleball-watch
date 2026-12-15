// swift-tools-version: 5.9
import PackageDescription

// Las reglas del pickleball, sin nada de pantallas. Al ir separadas,
// se pueden probar en cualquier ordenador (Linux, Windows o Mac).
let package = Package(
    name: "MarcadorCore",
    platforms: [.watchOS(.v10), .macOS(.v13)],
    products: [
        .library(name: "MarcadorCore", targets: ["MarcadorCore"])
    ],
    targets: [
        .target(name: "MarcadorCore"),
        .testTarget(name: "MarcadorCoreTests", dependencies: ["MarcadorCore"])
    ]
)
