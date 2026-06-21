/// O personagem do jogo. Reage ao comportamento do usuário nas sessões de foco.
/// `affection` (0...100) é o vínculo acumulado; o humor deriva das últimas ações.
public struct Dode: Equatable, Sendable {
    public let name: String
    public private(set) var mood: Mood
    public private(set) var affection: Int

    public init(name: String, mood: Mood = .content, affection: Int = 50) {
        self.name = name
        self.mood = mood
        self.affection = Self.clampAffection(affection)
    }

    /// Usuário completou uma sessão de foco: dôde feliz, vínculo sobe.
    public mutating func celebrateCompletedSession() {
        mood = .happy
        affection = Self.clampAffection(affection + 5)
    }

    /// Usuário abandonou a sessão (saiu do app): dôde triste, vínculo cai.
    public mutating func sufferAbandonedSession() {
        mood = .sad
        affection = Self.clampAffection(affection - 10)
    }

    private static func clampAffection(_ value: Int) -> Int {
        min(max(value, 0), 100)
    }
}
