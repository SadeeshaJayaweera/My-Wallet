import Charts
import SwiftUI
import WalletCore

/// Analytics dashboard showing income vs expense, category breakdown, and top merchants.
public struct AnalyticsView: View {
    @State private var viewModel: AnalyticsViewModel

    public init(viewModel: AnalyticsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        List {
            Section("Cashflow") {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Income")
                            .font(TypographyTokens.caption)
                            .foregroundStyle(ColorTokens.textSecondary)
                        Text("\(viewModel.cashflow.income)")
                            .font(TypographyTokens.headline)
                            .foregroundStyle(ColorTokens.income)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("Expense")
                            .font(TypographyTokens.caption)
                            .foregroundStyle(ColorTokens.textSecondary)
                        Text("\(viewModel.cashflow.expense)")
                            .font(TypographyTokens.headline)
                            .foregroundStyle(ColorTokens.expense)
                    }
                }
            }

            if !viewModel.categorySpend.isEmpty {
                Section("Spending by Category") {
                    Chart(viewModel.categorySpend) { item in
                        BarMark(
                            x: .value("Category", String(item.categoryID.uuidString.prefix(6))),
                            y: .value("Amount", NSDecimalNumber(decimal: item.total).doubleValue)
                        )
                    }
                    .frame(height: 180)
                }
            }

            if !viewModel.topMerchants.isEmpty {
                Section("Top Merchants") {
                    ForEach(viewModel.topMerchants) { merchant in
                        HStack {
                            Text(merchant.merchant)
                            Spacer()
                            Text("\(merchant.total)")
                                .foregroundStyle(ColorTokens.textSecondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Analytics")
        .task { await viewModel.load() }
    }
}
