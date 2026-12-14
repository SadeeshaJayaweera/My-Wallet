import Foundation

/// Represents a participant's net balance in a shared expense group.
public struct ParticipantBalance: Identifiable, Sendable, Equatable {
    public var id: String { name }
    public let name: String
    public let netOwed: Decimal

    public init(name: String, netOwed: Decimal) {
        self.name = name
        self.netOwed = netOwed
    }
}

/// Splits shared expenses equally among participants.
public struct SharedExpenseSplitter: Sendable {
    public init() {}

    /// Computes equal per-person share and net balances (positive = owed to them, negative = they
    /// owe).
    public func equalSplit(
        total: Decimal,
        paidBy payer: String,
        participants: [String]
    ) -> [ParticipantBalance] {
        guard !participants.isEmpty, total > 0 else { return [] }
        let share = total / Decimal(participants.count)
        return participants.map { person in
            let net = person == payer ? (total - share) : -share
            return ParticipantBalance(name: person, netOwed: net)
        }
    }
}
