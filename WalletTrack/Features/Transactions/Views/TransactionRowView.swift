import SwiftUI
import WalletCore

/// Single transaction row displaying category icon, merchant/note, time, and formatted amount.
public struct TransactionRowView: View {
    private let transaction: TransactionSnapshot
    private let categoryName: String
    private let categoryIconName: String
    private let accountName: String

    /// Creates a transaction row view.
    public init(
        transaction: TransactionSnapshot,
        categoryName: String = "Uncategorized",
        categoryIconName: String = "tag",
        accountName: String = ""
    ) {
        self.transaction = transaction
        self.categoryName = categoryName
        self.categoryIconName = categoryIconName
        self.accountName = accountName
    }

    public var body: some View {
        HStack(spacing: SpacingTokens.md) {
            CategoryIcon(
                systemName: categoryIconName,
                tint: iconTint
            )

            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                Text(displayTitle)
                    .font(TypographyTokens.body)
                    .foregroundStyle(ColorTokens.textPrimary)
                    .lineLimit(1)

                HStack(spacing: SpacingTokens.xs) {
                    Text(subtitle)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .lineLimit(1)

                    if transaction.needsReview {
                        WTBadge("Review", tone: .warning)
                    }
                }
            }

            Spacer(minLength: SpacingTokens.sm)

            AmountLabel(
                amount: transaction.money.amount,
                currencyCode: transaction.money.currency.rawValue,
                kind: amountKind
            )
        }
        .padding(.vertical, SpacingTokens.xs)
        .accessibilityElement(children: .combine)
    }

    private var displayTitle: String {
        if !transaction.merchant.isEmpty {
            return transaction.merchant
        }
        return categoryName
    }

    private var subtitle: String {
        if accountName.isEmpty {
            return categoryName
        }
        return "\(categoryName) • \(accountName)"
    }

    private var iconTint: Color {
        switch transaction.kind {
        case .expense: ColorTokens.expenseRed
        case .income: ColorTokens.incomeGreen
        case .transfer: ColorTokens.transferBlue
        }
    }

    private var amountKind: AmountDisplayKind {
        switch transaction.kind {
        case .expense: .expense
        case .income: .income
        case .transfer: .transfer
        }
    }
}

#Preview("Light") {
    let tx = TransactionSnapshot(
        kind: .expense,
        money: Money(amount: 1250, currency: .lkr),
        accountID: UUID(),
        merchant: "Keells Supermarket"
    )
    TransactionRowView(
        transaction: tx,
        categoryName: "Groceries",
        categoryIconName: "cart",
        accountName: "Main Bank"
    )
    .padding()
}

#Preview("Dark") {
    let tx = TransactionSnapshot(
        kind: .income,
        money: Money(amount: 75000, currency: .lkr),
        accountID: UUID(),
        merchant: "Salary"
    )
    TransactionRowView(
        transaction: tx,
        categoryName: "Salary",
        categoryIconName: "banknote",
        accountName: "Main Bank"
    )
    .padding()
    .preferredColorScheme(.dark)
}
