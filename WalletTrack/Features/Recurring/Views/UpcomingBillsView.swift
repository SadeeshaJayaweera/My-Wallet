import SwiftUI
import WalletCore

/// Displays upcoming recurring bills over the next 30 days.
public struct UpcomingBillsView: View {
    private let bills: [RecurringRuleSnapshot]

    public init(bills: [RecurringRuleSnapshot]) {
        self.bills = bills
    }

    public var body: some View {
        List {
            Section("Next 30 Days") {
                if bills.isEmpty {
                    WTEmptyState(
                        systemImage: "calendar",
                        title: "No Upcoming Bills",
                        message: "Recurring bills due in the next 30 days will appear here."
                    )
                } else {
                    ForEach(bills) { bill in
                        HStack {
                            VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                                Text(bill.title)
                                    .font(TypographyTokens.headline)
                                Text(bill.nextDueDate, style: .date)
                                    .font(TypographyTokens.caption)
                                    .foregroundStyle(ColorTokens.textSecondary)
                            }
                            Spacer()
                            Text("\(bill.amount.currency.rawValue) \(bill.amount.amount)")
                                .foregroundStyle(ColorTokens.expense)
                        }
                    }
                }
            }
        }
        .navigationTitle("Upcoming Bills")
    }
}
