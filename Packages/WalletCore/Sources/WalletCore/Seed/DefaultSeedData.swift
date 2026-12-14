import Foundation

/// Default accounts and categories seeded on first launch.
public enum DefaultSeedData {
    /// Default starter accounts.
    public static func accounts(currency: CurrencyCode = .lkr) -> [AccountSnapshot] {
        [
            AccountSnapshot(
                name: "Cash",
                type: .cash,
                currency: currency,
                iconName: "banknote",
                sortOrder: 0
            ),
            AccountSnapshot(
                name: "Main Bank",
                type: .bank,
                currency: currency,
                iconName: "building.columns",
                sortOrder: 1
            )
        ]
    }

    /// Default expense and income categories.
    public static func categories() -> [CategorySnapshot] {
        [
            CategorySnapshot(
                name: "Food & Dining",
                iconName: "fork.knife",
                colorToken: "expenseRed",
                kind: .expense,
                sortOrder: 0
            ),
            CategorySnapshot(
                name: "Groceries",
                iconName: "cart",
                colorToken: "expenseRed",
                kind: .expense,
                sortOrder: 1
            ),
            CategorySnapshot(
                name: "Transport",
                iconName: "car",
                colorToken: "warning",
                kind: .expense,
                sortOrder: 2
            ),
            CategorySnapshot(
                name: "Bills & Utilities",
                iconName: "bolt",
                colorToken: "warning",
                kind: .expense,
                sortOrder: 3
            ),
            CategorySnapshot(
                name: "Salary",
                iconName: "banknote",
                colorToken: "incomeGreen",
                kind: .income,
                sortOrder: 4
            )
        ]
    }
}
