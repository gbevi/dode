/// Carteira do jogador. Crédito sempre soma; débito falha se faltar saldo.
public struct Wallet: Equatable, Sendable {
    public private(set) var balance: Coins

    public init(balance: Coins = .zero) {
        self.balance = balance
    }

    public enum WalletError: Error, Equatable {
        case insufficientFunds(needed: Coins, available: Coins)
    }

    public mutating func credit(_ coins: Coins) {
        balance = balance + coins
    }

    public mutating func debit(_ coins: Coins) throws {
        guard balance >= coins else {
            throw WalletError.insufficientFunds(needed: coins, available: balance)
        }
        balance = Coins(balance.amount - coins.amount)
    }
}
