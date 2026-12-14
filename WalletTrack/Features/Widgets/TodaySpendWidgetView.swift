import SwiftUI

/// Snapshot data rendered by the Today's Spend Home/Lock Screen widget.
public struct TodaySpendSummary: Sendable, Equatable {
    public let spentToday: Decimal
    public let budgetRemaining: Decimal
    public let currencyCode: String

    public init(spentToday: Decimal, budgetRemaining: Decimal, currencyCode: String) {
        self.spentToday = spentToday
        self.budgetRemaining = budgetRemaining
        self.currencyCode = currencyCode
    }
}

/// Widget view displaying today's spend and remaining budget.
public struct TodaySpendWidgetView: View {
    public let summary: TodaySpendSummary

    public init(summary: TodaySpendSummary) {
        self.summary = summary
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xs) {
            Text("Today's Spend")
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)
            Text("\(summary.currencyCode) \(summary.spentToday)")
                .font(TypographyTokens.titleMedium)
                .foregroundStyle(ColorTokens.expense)
            Spacer()
            Text("Budget left: \(summary.currencyCode) \(summary.budgetRemaining)")
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)
        }
        .padding(SpacingTokens.md)
    }
}

#Preview {
    TodaySpendWidgetView(
        summary: TodaySpendSummary(
            spentToday: 1250,
            budgetRemaining: 8750,
            currencyCode: "LKR"
        )
    )
}
