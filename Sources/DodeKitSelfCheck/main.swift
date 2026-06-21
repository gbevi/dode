import Foundation
import DodeKit

// Auto-verificação do núcleo DodeKit em Swift puro.
// Substituto temporário do XCTest enquanto o Xcode completo não está instalado.
// Rode com: swift run DodeKitSelfCheck

var checks = 0
var failures = 0

@MainActor func expect(_ condition: Bool, _ message: String) {
    checks += 1
    if condition {
        print("  ✓ \(message)")
    } else {
        failures += 1
        print("  ✗ \(message)")
    }
}

@MainActor func expectThrows(_ message: String, _ block: () throws -> Void) {
    checks += 1
    do {
        try block()
        failures += 1
        print("  ✗ \(message) (esperava um erro, mas não lançou)")
    } catch {
        print("  ✓ \(message)")
    }
}

// MARK: - Test doubles

final class InMemoryFocusSessionRepository: FocusSessionRepository {
    private var storage: [UUID: FocusSession] = [:]
    func find(id: UUID) -> FocusSession? { storage[id] }
    func save(_ session: FocusSession) { storage[session.id] = session }
}

final class InMemoryWalletRepository: WalletRepository {
    private var wallet: Wallet
    init(_ wallet: Wallet = Wallet()) { self.wallet = wallet }
    func load() -> Wallet { wallet }
    func save(_ wallet: Wallet) { self.wallet = wallet }
}

final class InMemoryDodeRepository: DodeRepository {
    private var dode: Dode
    init(_ dode: Dode) { self.dode = dode }
    func load() -> Dode { dode }
    func save(_ dode: Dode) { self.dode = dode }
}

// MARK: - Domínio

print("Coins")
expect(Coins(10) + Coins(5) == Coins(15), "soma")
expect(Coins(3) < Coins(4) && Coins(5) >= Coins(5), "comparação")

print("Wallet")
var wallet = Wallet(balance: Coins(10))
wallet.credit(Coins(5))
expect(wallet.balance == Coins(15), "crédito soma")
do {
    var w = Wallet(balance: Coins(10))
    try w.debit(Coins(4))
    expect(w.balance == Coins(6), "débito com saldo")
} catch {
    expect(false, "débito com saldo (lançou \(error))")
}
expectThrows("débito sem saldo falha") {
    var w = Wallet(balance: Coins(10))
    try w.debit(Coins(20))
}

print("FocusSession")
do {
    var s = FocusSession(id: UUID(), plannedDuration: 1500, startedAt: Date())
    s.complete()
    expect(s.state == .completed, "completar muda estado")
}
do {
    var s = FocusSession(id: UUID(), plannedDuration: 1500, startedAt: Date())
    s.abandon()
    s.complete() // no-op
    expect(s.state == .abandoned, "não completa sessão já abandonada")
}

print("Dode")
do {
    var d = Dode(name: "DôDe", mood: .content, affection: 50)
    d.celebrateCompletedSession()
    expect(d.mood == .happy && d.affection == 55, "fica feliz ao completar")
}
do {
    var d = Dode(name: "DôDe", mood: .happy, affection: 50)
    d.sufferAbandonedSession()
    expect(d.mood == .sad && d.affection == 40, "fica triste ao abandonar")
}
do {
    var d = Dode(name: "DôDe", affection: 98)
    d.celebrateCompletedSession()
    expect(d.affection == 100, "afeição não passa do teto")
}

print("MinutesRewardPolicy")
do {
    var s = FocusSession(id: UUID(), plannedDuration: 25 * 60, startedAt: Date())
    s.complete()
    expect(MinutesRewardPolicy().reward(for: s) == Coins(25), "recompensa por minuto")
}
do {
    let s = FocusSession(id: UUID(), plannedDuration: 25 * 60, startedAt: Date())
    expect(MinutesRewardPolicy().reward(for: s) == .zero, "sessão não concluída não recompensa")
}

// MARK: - Caso de uso

print("CompleteFocusSessionUseCase")
do {
    let id = UUID()
    let sessions = InMemoryFocusSessionRepository()
    sessions.save(FocusSession(id: id, plannedDuration: 25 * 60, startedAt: Date()))
    let walletRepo = InMemoryWalletRepository()
    let dodes = InMemoryDodeRepository(Dode(name: "DôDe"))
    let complete = CompleteFocusSessionUseCase(
        sessions: sessions, wallet: walletRepo, dodes: dodes,
        rewardPolicy: MinutesRewardPolicy()
    )
    do {
        let reward = try complete(sessionID: id)
        expect(reward == Coins(25), "conclui e credita 25 moedas")
        expect(walletRepo.load().balance == Coins(25), "carteira atualizada")
        expect(dodes.load().mood == .happy, "dôde fica feliz")
        expect(sessions.find(id: id)?.state == .completed, "sessão marcada como concluída")
    } catch {
        expect(false, "conclusão lançou erro inesperado: \(error)")
    }
}
expectThrows("sessão inexistente falha") {
    let complete = CompleteFocusSessionUseCase(
        sessions: InMemoryFocusSessionRepository(),
        wallet: InMemoryWalletRepository(),
        dodes: InMemoryDodeRepository(Dode(name: "DôDe")),
        rewardPolicy: MinutesRewardPolicy()
    )
    _ = try complete(sessionID: UUID())
}

// MARK: - Resultado

print("\n\(checks - failures)/\(checks) verificações passaram")
if failures > 0 {
    print("FALHOU")
    exit(1)
}
print("OK")
