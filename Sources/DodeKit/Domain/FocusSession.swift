import Foundation

/// Uma sessão de foco. Pequena máquina de estados: começa `running` e termina
/// em `completed` (objetivo cumprido) ou `abandoned` (usuário saiu do app).
public struct FocusSession: Identifiable, Equatable, Sendable {
    public enum State: Equatable, Sendable {
        case running
        case completed
        case abandoned
    }

    public let id: UUID
    /// Duração planejada da sessão, em segundos.
    public let plannedDuration: TimeInterval
    public let startedAt: Date
    public private(set) var state: State

    public init(
        id: UUID,
        plannedDuration: TimeInterval,
        startedAt: Date,
        state: State = .running
    ) {
        self.id = id
        self.plannedDuration = plannedDuration
        self.startedAt = startedAt
        self.state = state
    }

    public var isActive: Bool { state == .running }

    /// Marca como concluída. No-op se a sessão já terminou.
    public mutating func complete() {
        guard state == .running else { return }
        state = .completed
    }

    /// Marca como abandonada. No-op se a sessão já terminou.
    public mutating func abandon() {
        guard state == .running else { return }
        state = .abandoned
    }
}
