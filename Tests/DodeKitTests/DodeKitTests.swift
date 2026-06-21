import XCTest
@testable import DodeKit

// Usamos XCTest (e não Swift Testing) porque o framework `Testing` só vem com o
// Xcode completo; XCTest funciona com as Command Line Tools. Quando o Xcode
// estiver instalado, dá pra migrar pra Swift Testing se quisermos.

// MARK: - Domínio

final class CoinsTests: XCTestCase {
    func testSoma() {
        XCTAssertEqual(Coins(10) + Coins(5), Coins(15))
    }

    func testComparacao() {
        XCTAssertTrue(Coins(3) < Coins(4))
        XCTAssertTrue(Coins(5) >= Coins(5))
    }
}

final class WalletTests: XCTestCase {
    func testCreditoSoma() {
        var wallet = Wallet(balance: Coins(10))
        wallet.credit(Coins(5))
        XCTAssertEqual(wallet.balance, Coins(15))
    }

    func testDebitoComSaldo() throws {
        var wallet = Wallet(balance: Coins(10))
        try wallet.debit(Coins(4))
        XCTAssertEqual(wallet.balance, Coins(6))
    }

    func testDebitoSemSaldoFalha() {
        var wallet = Wallet(balance: Coins(10))
        XCTAssertThrowsError(try wallet.debit(Coins(20))) { error in
            XCTAssertEqual(
                error as? Wallet.WalletError,
                .insufficientFunds(needed: Coins(20), available: Coins(10))
            )
        }
    }
}

final class FocusSessionTests: XCTestCase {
    func testCompletarMudaEstado() {
        var session = FocusSession(id: UUID(), plannedDuration: 1500, startedAt: Date())
        session.complete()
        XCTAssertEqual(session.state, .completed)
    }

    func testNaoCompletaSessaoJaAbandonada() {
        var session = FocusSession(id: UUID(), plannedDuration: 1500, startedAt: Date())
        session.abandon()
        session.complete() // no-op
        XCTAssertEqual(session.state, .abandoned)
    }
}

final class DodeTests: XCTestCase {
    func testFicaFelizAoCompletar() {
        var dode = Dode(name: "DôDe", mood: .content, affection: 50)
        dode.celebrateCompletedSession()
        XCTAssertEqual(dode.mood, .happy)
        XCTAssertEqual(dode.affection, 55)
    }

    func testFicaTristeAoAbandonar() {
        var dode = Dode(name: "DôDe", mood: .happy, affection: 50)
        dode.sufferAbandonedSession()
        XCTAssertEqual(dode.mood, .sad)
        XCTAssertEqual(dode.affection, 40)
    }

    func testAfeicaoNaoPassaDosLimites() {
        var dode = Dode(name: "DôDe", affection: 98)
        dode.celebrateCompletedSession()
        XCTAssertEqual(dode.affection, 100) // teto
    }
}

final class RewardPolicyTests: XCTestCase {
    func testRecompensaPorMinuto() {
        var session = FocusSession(id: UUID(), plannedDuration: 25 * 60, startedAt: Date())
        session.complete()
        XCTAssertEqual(MinutesRewardPolicy().reward(for: session), Coins(25))
    }

    func testSessaoNaoConcluidaNaoRecompensa() {
        let session = FocusSession(id: UUID(), plannedDuration: 25 * 60, startedAt: Date())
        XCTAssertEqual(MinutesRewardPolicy().reward(for: session), .zero)
    }
}

// MARK: - Caso de uso

final class CompleteFocusSessionUseCaseTests: XCTestCase {
    func testConcluiCreditaEAnima() throws {
        let id = UUID()
        let sessions = InMemoryFocusSessionRepository()
        sessions.save(FocusSession(id: id, plannedDuration: 25 * 60, startedAt: Date()))
        let wallet = InMemoryWalletRepository()
        let dodes = InMemoryDodeRepository(Dode(name: "DôDe"))

        let complete = CompleteFocusSessionUseCase(
            sessions: sessions, wallet: wallet, dodes: dodes,
            rewardPolicy: MinutesRewardPolicy()
        )

        let reward = try complete(sessionID: id)

        XCTAssertEqual(reward, Coins(25))
        XCTAssertEqual(wallet.load().balance, Coins(25))
        XCTAssertEqual(dodes.load().mood, .happy)
        XCTAssertEqual(sessions.find(id: id)?.state, .completed)
    }

    func testSessaoInexistenteFalha() {
        let complete = CompleteFocusSessionUseCase(
            sessions: InMemoryFocusSessionRepository(),
            wallet: InMemoryWalletRepository(),
            dodes: InMemoryDodeRepository(Dode(name: "DôDe")),
            rewardPolicy: MinutesRewardPolicy()
        )
        XCTAssertThrowsError(try complete(sessionID: UUID())) { error in
            XCTAssertEqual(error as? CompleteFocusSessionUseCase.Error, .sessionNotFound)
        }
    }
}

// MARK: - Repositórios in-memory (test doubles)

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
