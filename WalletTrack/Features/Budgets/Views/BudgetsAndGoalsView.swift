import SwiftUI
import WalletCore

/// Displays monthly/weekly category budgets with progress rings and savings goals.
public struct BudgetsAndGoalsView: View {
    @State private var viewModel: BudgetsAndGoalsViewModel

    public init(viewModel: BudgetsAndGoalsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        List {
            Section("Budgets") {
                if viewModel.budgets.isEmpty {
                    Text("No budgets configured yet.")
                        .foregroundStyle(ColorTokens.textSecondary)
                } else {
                    ForEach(viewModel.budgets) { budget in
                        let progress = viewModel.progressByBudgetID[budget.id]
                        HStack {
                            ProgressRing(progress: progress?.fraction ?? 0, size: 36)
                            VStack(alignment: .leading) {
                                Text(budget.period.rawValue.capitalized)
                                    .font(TypographyTokens.headline)
                                Text("Remaining: \(progress?.remaining ?? budget.limit.amount)")
                                    .font(TypographyTokens.caption)
                                    .foregroundStyle(ColorTokens.textSecondary)
                            }
                            Spacer()
                            if let alert = progress?.alertLevel, alert != .none {
                                WTBadge(
                                    text: alert == .exceeded100 ? "100%" : "80%",
                                    style: alert == .exceeded100 ? .expense : .warning
                                )
                            }
                        }
                    }
                }
            }

            Section("Savings Goals") {
                if viewModel.goals.isEmpty {
                    Text("No savings goals yet.")
                        .foregroundStyle(ColorTokens.textSecondary)
                } else {
                    ForEach(viewModel.goals) { goal in
                        HStack {
                            ProgressRing(progress: viewModel.goalFraction(for: goal), size: 36)
                            VStack(alignment: .leading) {
                                Text(goal.name)
                                    .font(TypographyTokens.headline)
                                Text("\(goal.savedAmount.amount) / \(goal.targetAmount.amount)")
                                    .font(TypographyTokens.caption)
                                    .foregroundStyle(ColorTokens.textSecondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Budgets & Goals")
        .task { await viewModel.load() }
    }
}
