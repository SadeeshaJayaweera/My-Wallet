import SwiftUI
import WalletCore

/// Zero-based envelope budgeting screen showing unallocated income ("Ready to Assign").
public struct EnvelopeBudgetView: View {
    public struct EnvelopeItem: Identifiable, Sendable {
        public var id: String { name }
        public let name: String
        public let assigned: Decimal
        public let spent: Decimal

        public init(name: String, assigned: Decimal, spent: Decimal) {
            self.name = name
            self.assigned = assigned
            self.spent = spent
        }
    }

    private let readyToAssign: Decimal
    private let envelopes: [EnvelopeItem]

    public init(readyToAssign: Decimal, envelopes: [EnvelopeItem]) {
        self.readyToAssign = readyToAssign
        self.envelopes = envelopes
    }

    public var body: some View {
        List {
            Section {
                HStack {
                    VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                        Text("Ready to Assign")
                            .font(TypographyTokens.caption)
                            .foregroundStyle(ColorTokens.textSecondary)
                        Text("LKR \(readyToAssign)")
                            .font(TypographyTokens.titleMedium)
                            .foregroundStyle(
                                readyToAssign >= 0 ? ColorTokens.income : ColorTokens
                                    .expense
                            )
                    }
                    Spacer()
                    WTBadge(text: readyToAssign == 0 ? "Zero-Based" : "Assign", style: .income)
                }
            }

            Section("Category Envelopes") {
                ForEach(envelopes) { env in
                    VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                        HStack {
                            Text(env.name)
                                .font(TypographyTokens.headline)
                            Spacer()
                            Text("LKR \(env.assigned - env.spent) left")
                                .font(TypographyTokens.caption)
                                .foregroundStyle(ColorTokens.textSecondary)
                        }
                        ProgressView(
                            value: NSDecimalNumber(decimal: env.spent).doubleValue,
                            total: max(1, NSDecimalNumber(decimal: env.assigned).doubleValue)
                        )
                    }
                    .padding(.vertical, SpacingTokens.xxs)
                }
            }
        }
        .navigationTitle("Envelopes")
    }
}
