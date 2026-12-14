import SwiftUI
import WalletCore

/// Displays recurring bills/rules and detected subscription candidates.
public struct RecurringListView: View {
    @State private var viewModel: RecurringViewModel

    public init(viewModel: RecurringViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        List {
            Section("Recurring Rules") {
                if viewModel.rules.isEmpty {
                    Text("No recurring rules configured.")
                        .foregroundStyle(ColorTokens.textSecondary)
                } else {
                    ForEach(viewModel.rules) { rule in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(rule.title)
                                    .font(TypographyTokens.headline)
                                Text(rule.frequency.rawValue.capitalized)
                                    .font(TypographyTokens.caption)
                                    .foregroundStyle(ColorTokens.textSecondary)
                            }
                            Spacer()
                            Text("\(rule.amount.amount)")
                        }
                    }
                }
            }

            if !viewModel.detectedSubscriptions.isEmpty {
                Section("Detected Subscriptions") {
                    ForEach(viewModel.detectedSubscriptions) { sub in
                        HStack {
                            Text(sub.merchant)
                            Spacer()
                            Text("\(sub.amount) (\(sub.occurrences)x)")
                                .foregroundStyle(ColorTokens.textSecondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Recurring")
        .task { await viewModel.load() }
    }
}
