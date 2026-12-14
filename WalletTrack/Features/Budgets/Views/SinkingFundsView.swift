import SwiftUI

/// Sinking funds & rollover vaults for planned annual expenses.
public struct SinkingFundsView: View {
    public struct SinkingFundItem: Identifiable, Sendable {
        public var id: String { name }
        public let name: String
        public let saved: Decimal
        public let target: Decimal

        public init(name: String, saved: Decimal, target: Decimal) {
            self.name = name
            self.saved = saved
            self.target = target
        }
    }

    private let funds: [SinkingFundItem]

    public init(funds: [SinkingFundItem]) {
        self.funds = funds
    }

    public var body: some View {
        List {
            Section("Sinking Fund Vaults") {
                ForEach(funds) { fund in
                    let ratio = fund.target > 0
                        ? NSDecimalNumber(decimal: fund.saved / fund.target).doubleValue
                        : 0
                    HStack(spacing: SpacingTokens.md) {
                        ProgressRing(progress: min(1.0, max(0.0, ratio)))
                            .frame(width: 40, height: 40)
                        VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                            Text(fund.name)
                                .font(TypographyTokens.headline)
                            Text("LKR \(fund.saved) / LKR \(fund.target)")
                                .font(TypographyTokens.caption)
                                .foregroundStyle(ColorTokens.textSecondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Sinking Funds")
    }
}
