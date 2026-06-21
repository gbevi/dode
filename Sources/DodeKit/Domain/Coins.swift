import Foundation

/// Value object da moeda do jogo. Nunca é negativa (invariante garantida na criação).
public struct Coins: Equatable, Comparable, Hashable, Sendable {
    public let amount: Int

    public init(_ amount: Int) {
        precondition(amount >= 0, "Coins não podem ser negativas")
        self.amount = amount
    }

    public static let zero = Coins(0)

    public static func + (lhs: Coins, rhs: Coins) -> Coins {
        Coins(lhs.amount + rhs.amount)
    }

    public static func < (lhs: Coins, rhs: Coins) -> Bool {
        lhs.amount < rhs.amount
    }
}
