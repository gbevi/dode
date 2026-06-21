import Foundation

/// Caso de uso: concluir uma sessão de foco com sucesso.
/// Orquestra o domínio — conclui a sessão, calcula a recompensa, credita a
/// carteira e deixa o dôde feliz. Não conhece UI nem persistência concreta.
public struct CompleteFocusSessionUseCase {
    private let sessions: FocusSessionRepository
    private let wallet: WalletRepository
    private let dodes: DodeRepository
    private let rewardPolicy: RewardPolicy

    public init(
        sessions: FocusSessionRepository,
        wallet: WalletRepository,
        dodes: DodeRepository,
        rewardPolicy: RewardPolicy
    ) {
        self.sessions = sessions
        self.wallet = wallet
        self.dodes = dodes
        self.rewardPolicy = rewardPolicy
    }

    public enum Error: Swift.Error, Equatable {
        case sessionNotFound
        case sessionNotRunning
    }

    /// Conclui a sessão e retorna a recompensa creditada.
    @discardableResult
    public func callAsFunction(sessionID: UUID) throws -> Coins {
        guard var session = sessions.find(id: sessionID) else {
            throw Error.sessionNotFound
        }
        guard session.isActive else {
            throw Error.sessionNotRunning
        }

        session.complete()
        let reward = rewardPolicy.reward(for: session)

        var currentWallet = wallet.load()
        currentWallet.credit(reward)

        var dode = dodes.load()
        dode.celebrateCompletedSession()

        sessions.save(session)
        wallet.save(currentWallet)
        dodes.save(dode)

        return reward
    }
}
