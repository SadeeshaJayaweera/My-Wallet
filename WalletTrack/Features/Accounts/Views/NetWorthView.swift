import SwiftUI
import WalletCore

/// Displays total assets, liabilities, net worth, and credit card utilization.
public struct NetWorthView: View {
    private let summary: NetWorthSummary
    private let cardUtilization: Double

    public init(summary: NetWorthSummary, cardUtilization: Double = 0) {
        self.summary = summary
        self.cardUtilization = cardUtilization
    }

    public var body: some View {
        List {
            Section("Net Worth") {
                VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                    Text("Total Net Worth")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                    Text("LKR \(summary.netWorth)")
                        .font(TypographyTokens.displayLarge)
                }
                HStack {
                    Text("Assets")
                    Spacer()
                    Text("LKR \(summary.assets)")
                        .foregroundStyle(ColorTokens.income)
                }
                HStack {
                    Text("Liabilities")
                    Spacer()
                    Text("LKR \(summary.liabilities)")
                        .foregroundStyle(ColorTokens.expense)
                }
            }

            Section("Credit Utilization") {
                HStack {
                    ProgressRing(progress: cardUtilization / 100.0)
                        .frame(width: 40, height: 40)
                    VStack(alignment: .leading) {
                        Text("Card Utilization")
                            .font(TypographyTokens.headline)
                        Text("\(Int(cardUtilization))% of credit limit used")
                            .font(TypographyTokens.caption)
                            .foregroundStyle(ColorTokens.textSecondary)
                    }
                }
            }
        }
        .navigationTitle("Net Worth")
    }
}

#Preview {
    NavigationStack {
        NetWorthView(
            summary: NetWorthSummary(assets: 302_550, liabilities: 15000),
            cardUtilization: 18
        )
    }
}
