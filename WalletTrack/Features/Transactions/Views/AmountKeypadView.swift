import SwiftUI
import WalletCore

/// Numeric keypad for entering monetary amounts with 44pt+ accessible tap targets.
public struct AmountKeypadView: View {
    @Binding private var keypad: AmountKeypadState
    private let haptics: any HapticsServiceProtocol

    private let rows: [[Key]] = [
        [.digit("1"), .digit("2"), .digit("3")],
        [.digit("4"), .digit("5"), .digit("6")],
        [.digit("7"), .digit("8"), .digit("9")],
        [.decimal, .digit("0"), .backspace]
    ]

    /// Creates an amount keypad bound to `AmountKeypadState`.
    public init(
        keypad: Binding<AmountKeypadState>,
        haptics: any HapticsServiceProtocol = UIKitHapticsService()
    ) {
        _keypad = keypad
        self.haptics = haptics
    }

    public var body: some View {
        VStack(spacing: SpacingTokens.sm) {
            ForEach(rows.indices, id: \.self) { rowIndex in
                HStack(spacing: SpacingTokens.sm) {
                    ForEach(rows[rowIndex], id: \.self) { key in
                        keyButton(for: key)
                    }
                }
            }
        }
    }

    private func keyButton(for key: Key) -> some View {
        Button {
            haptics.trigger(.selection)
            switch key {
            case let .digit(char):
                keypad.appendDigit(char)
            case .decimal:
                keypad.appendDecimalSeparator()
            case .backspace:
                keypad.backspace()
            }
        } label: {
            Group {
                if case .backspace = key {
                    Image(systemName: "delete.left")
                } else {
                    Text(key.label)
                }
            }
            .font(TypographyTokens.title2)
            .foregroundStyle(ColorTokens.textPrimary)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(ColorTokens.surface)
            .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(key.accessibilityLabel)
    }

    private enum Key: Hashable {
        case digit(Character)
        case decimal
        case backspace

        var label: String {
            switch self {
            case let .digit(char): String(char)
            case .decimal: "."
            case .backspace: "Delete"
            }
        }

        var accessibilityLabel: String {
            switch self {
            case let .digit(char): String(char)
            case .decimal: "Decimal point"
            case .backspace: "Delete digit"
            }
        }
    }
}

#Preview("Light") {
    @Previewable @State var state = AmountKeypadState(initialAmount: 1250)
    AmountKeypadView(keypad: $state, haptics: NoopHapticsService())
        .padding()
}

#Preview("Dark") {
    @Previewable @State var state = AmountKeypadState(initialAmount: 1250)
    AmountKeypadView(keypad: $state, haptics: NoopHapticsService())
        .padding()
        .preferredColorScheme(.dark)
}
