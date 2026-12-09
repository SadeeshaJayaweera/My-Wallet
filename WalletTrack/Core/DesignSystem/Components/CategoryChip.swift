import SwiftUI
import WalletCore

/// Selectable capsule chip representing a spending or income category with a
/// minimum 44pt hit area, haptic feedback, and VoiceOver selection traits.
public struct CategoryChip: View {
    private let title: String
    private let systemImage: String
    private let tint: Color
    private let isSelected: Bool
    private let haptics: HapticsServicing?
    private let action: () -> Void

    /// Creates a selectable category chip.
    public init(
        title: String,
        systemImage: String,
        tint: Color = ColorTokens.accent,
        isSelected: Bool = false,
        haptics: HapticsServicing? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.tint = tint
        self.isSelected = isSelected
        self.haptics = haptics
        self.action = action
    }

    public var body: some View {
        Button {
            haptics?.trigger(.selection)
            action()
        } label: {
            HStack(spacing: SpacingTokens.xs) {
                Image(systemName: systemImage)
                    .font(TypographyTokens.subheadline)
                    .accessibilityHidden(true)
                Text(title)
                    .font(TypographyTokens.callout)
                    .lineLimit(1)
            }
            .foregroundStyle(isSelected ? ColorTokens.surface : ColorTokens.textPrimary)
            .padding(.horizontal, SpacingTokens.md)
            .padding(.vertical, SpacingTokens.xs)
            .frame(minHeight: SpacingTokens.minTapTarget)
            .background(isSelected ? tint : ColorTokens.surface)
            .overlay(
                Capsule()
                    .stroke(
                        isSelected
                            ? tint
                            : ColorTokens.textSecondary.opacity(ColorTokens.subtleBorderOpacity),
                        lineWidth: SpacingTokens.borderThin
                    )
            )
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .wtAnimation(AnimationTokens.quick, value: isSelected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : [.isButton])
    }
}

private struct CategoryChipPreview: View {
    @State private var selected = "Groceries"

    var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            CategoryChip(
                title: "Groceries",
                systemImage: "cart.fill",
                isSelected: selected == "Groceries"
            ) {
                selected = "Groceries"
            }
            CategoryChip(
                title: "Transport",
                systemImage: "tram.fill",
                tint: ColorTokens.transfer,
                isSelected: selected == "Transport"
            ) {
                selected = "Transport"
            }
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    CategoryChipPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    CategoryChipPreview()
        .preferredColorScheme(.dark)
}
