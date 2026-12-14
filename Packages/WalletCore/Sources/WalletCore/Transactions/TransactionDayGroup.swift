import Foundation

/// A group of transactions occurring on the same calendar day.
public struct TransactionDayGroup: Identifiable, Equatable, Sendable {
    public let date: Date
    public let transactions: [TransactionSnapshot]

    public var id: Date { date }

    /// Creates a day group.
    public init(date: Date, transactions: [TransactionSnapshot]) {
        self.date = date
        self.transactions = transactions
    }

    /// Groups transactions by calendar day in descending date order.
    public static func group(
        _ transactions: [TransactionSnapshot],
        calendar: Calendar = .current
    ) -> [TransactionDayGroup] {
        let grouped = Dictionary(grouping: transactions) { tx in
            calendar.startOfDay(for: tx.occurredAt)
        }
        return grouped
            .map { day, items in
                TransactionDayGroup(
                    date: day,
                    transactions: items.sorted { $0.occurredAt > $1.occurredAt }
                )
            }
            .sorted { $0.date > $1.date }
    }
}
