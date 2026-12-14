import SwiftUI
import WalletCore

/// Shared expenses and group split settlement screen.
public struct SharedExpensesView: View {
    private let groupName: String
    private let balances: [ParticipantBalance]

    public init(groupName: String, balances: [ParticipantBalance]) {
        self.groupName = groupName
        self.balances = balances
    }

    public var body: some View {
        List {
            Section(groupName) {
                ForEach(balances) { person in
                    HStack {
                        Text(person.name)
                            .font(TypographyTokens.headline)
                        Spacer()
                        Text("LKR \(person.netOwed)")
                            .foregroundStyle(
                                person.netOwed >= 0 ? ColorTokens.income : ColorTokens
                                    .expense
                            )
                    }
                }
            }
        }
        .navigationTitle("Shared Expenses")
    }
}
