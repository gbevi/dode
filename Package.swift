// swift-tools-version: 6.0
import PackageDescription

// DodeKit: o núcleo puro do jogo (domínio + casos de uso).
// Sem dependência de SwiftUI/UIKit -> compila no terminal, independente do Xcode.
//
// Verificação: como as Command Line Tools NÃO trazem XCTest/Swift Testing, a
// suíte roda via um executável de auto-verificação (`swift run DodeKitSelfCheck`).
// O alvo de testes XCTest (Tests/DodeKitTests) fica pronto para quando o Xcode
// completo estiver instalado — aí é só reativar o `.testTarget` abaixo e usar
// `swift test`.
let package = Package(
    name: "DodeKit",
    platforms: [
        .iOS(.v17),
        .macOS(.v14) // permite rodar a verificação no host (CLI)
    ],
    products: [
        .library(name: "DodeKit", targets: ["DodeKit"])
    ],
    targets: [
        .target(name: "DodeKit"),
        .executableTarget(name: "DodeKitSelfCheck", dependencies: ["DodeKit"])
        // Reativar quando o Xcode estiver instalado:
        // .testTarget(name: "DodeKitTests", dependencies: ["DodeKit"])
    ]
)
