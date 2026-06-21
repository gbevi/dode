import Foundation

// Protocolos de repositório (DIP): a Aplicação define a interface; a Infra
// (SwiftData, no app) implementa. Em teste, usamos versões in-memory.
//
// NOTA: hoje são síncronos por simplicidade da fundação. Ao integrar SwiftData,
// estes métodos virarão `async` (e os casos de uso também). Ver CLAUDE.md.

public protocol FocusSessionRepository {
    func find(id: UUID) -> FocusSession?
    func save(_ session: FocusSession)
}

public protocol WalletRepository {
    func load() -> Wallet
    func save(_ wallet: Wallet)
}

public protocol DodeRepository {
    func load() -> Dode
    func save(_ dode: Dode)
}
