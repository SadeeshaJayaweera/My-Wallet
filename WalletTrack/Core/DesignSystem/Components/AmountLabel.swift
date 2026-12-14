import SwiftUI
import WalletCore

/// Displays a `Decimal` monetary value using monospaced-digit typography and
/// semantic sign coloring for income, expense, transfer, and neutral states.
public struct AmountLabel: View {
    /// Monetary magnitude stored as `Decimal`.
    public let amount: Decimal

    /// ISO 4217 currency code rendered alongside the number.
    public let currencyCode: String

    /// Semantic flow determining sign prefix, tint, and spoken VoiceOver text.
    public let kind: AmountKind

    /// Monospaced-digit font token used to render the formatted string.
    public let font: Font

    /// Whether fractional digits should be shown visually.
    public let showDecimals: Bool

    private let formatter: AmountDisplayFormatter

    /// Creates an amount label backed by `Decimal` and design-system tokens.
    public init(
        amount: Decimal,
        currencyCode: String = "LKR",
        kind: AmountKind = .neutral,
        font: Font = TypographyTokens.amountBody,
        showDecimals: Bool = true,
        formatter: AmountDisplayFormatter = AmountDisplayFormatter()
    ) {
        self.amount = amount
        self.currencyCode = currencyCode
        self.kind = kind
        self.font = font
        self.showDecimals = showDecimals
        self.formatter = formatter
    }

    public var body: some View {
        Text(formattedDisplayText)
            .font(font)
            .foregroundStyle(foregroundColor)
            .lineLimit(1)
            .minimumScaleFactor(TypographyTokens.amountMinimumScaleFactor)
            .accessibilityLabel(spokenAccessibilityLabel)
    }

    var formattedDisplayText: String {
        formatter.formattedText(
            amount: amount,
            currencyCode: currencyCode,
            kind: kind,
            showDecimals: showDecimals
        )
    }

    var spokenAccessibilityLabel: String {
        formatter.accessibilityLabel(
            amount: amount,
            currencyCode: currencyCode,
            kind: kind
        )
    }

    private var foregroundColor: Color {
        switch kind {
        case .income:
            ColorTokens.income
        case .expense:
            ColorTokens.expense
        case .transfer:
            ColorTokens.transfer
        case .neutral:
            ColorTokens.textPrimary
        }
    }
}

private struct AmountLabelPreview: View {
    var body: some View {
        VStack(alignment: .trailing, spacing: SpacingTokens.sm) {
            AmountLabel(
                amount: Decimal(1250),
                currencyCode: "LKR",
                kind: .expense,
                font: TypographyTokens.amountHero
            )
            AmountLabel(amount: Decimal(5000), currencyCode: "LKR", kind: .income)
            AmountLabel(amount: Decimal(350), currencyCode: "USD", kind: .transfer)
            AmountLabel(amount: Decimal(18420), currencyCode: "LKR", kind: .neutral)
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.surface)
    }
}

#Preview("Light") {
    AmountLabelPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    AmountLabelPreview()
        .preferredColorScheme(.dark)
}
