import SwiftUI

/// Accessible placeholder view shown when a list or feature has no records yet.
public struct WTEmptyState: View {
    private let systemImage: String
    private let title: String
    private let message: String
    private let actionTitle: String?
    private let action: (() -> Void)?

    /// Creates an empty-state view with an optional primary action button.
    public init(
        systemImage: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: SpacingTokens.md) {
            CategoryIcon(
                systemImage: systemImage,
                tint: ColorTokens.accent,
                baseSize: SpacingTokens.xxl
            )
            Text(title)
                .font(TypographyTokens.titleSmall)
                .foregroundStyle(ColorTokens.textPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textSecondary)
                .multilineTextAlignment(.center)

            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(TypographyTokens.callout)
                        .foregroundStyle(ColorTokens.surface)
                        .padding(.horizontal, SpacingTokens.lg)
                        .frame(minHeight: SpacingTokens.minTapTarget)
                        .background(ColorTokens.accent)
                        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
                }
                .buttonStyle(.plain)
                .wtAnimation(AnimationTokens.quick, value: actionTitle)
            }
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity)
    }
}

#Preview("Light") {
    WTEmptyState(
        systemImage: "tray",
        title: "No Transactions Yet",
        message: "Add your first expense or import a bank alert.",
        actionTitle: "Add Transaction"
    ) {}
        .background(ColorTokens.background)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    WTEmptyState(
        systemImage: "tray",
        title: "No Transactions Yet",
        message: "Add your first expense or import a bank alert.",
        actionTitle: "Add Transaction"
    ) {}
        .background(ColorTokens.background)
        .preferredColorScheme(.dark)
}
