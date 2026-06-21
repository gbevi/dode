/// Estratégia de recompensa (SOLID: aberto/fechado). Trocar a fórmula de moedas
/// não exige mexer nos casos de uso — basta outra implementação deste protocolo.
public protocol RewardPolicy: Sendable {
    func reward(for session: FocusSession) -> Coins
}

/// Política padrão: 1 moeda por minuto completado de foco.
/// Só recompensa sessões concluídas.
public struct MinutesRewardPolicy: RewardPolicy {
    public let coinsPerMinute: Int

    public init(coinsPerMinute: Int = 1) {
        self.coinsPerMinute = coinsPerMinute
    }

    public func reward(for session: FocusSession) -> Coins {
        guard session.state == .completed else { return .zero }
        let minutes = Int(session.plannedDuration / 60)
        return Coins(max(0, minutes * coinsPerMinute))
    }
}
