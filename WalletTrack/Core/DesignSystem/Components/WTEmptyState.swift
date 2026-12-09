import SwiftUI

/// Accessible placeholder view shown when a list or feature has no records yet.
public struct WTEmptyState: View {
    private let systemImage: String
    private let title: String
    private let message: String

    /// Creates an empty-state view with an icon, title, and supportive description.
    public init(
        systemImage: String,
        title: String,
        message: String
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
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
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") {
    WTEmptyState(
        systemImage: "tray",
        title: "No Transactions Yet",
        message: "Add your first expense or import a bank alert."
    )
    .background(ColorTokens.background)
    .preferredColorScheme(.light)
}

#Preview("Dark") {
    WTEmptyState(
        systemImage: "tray",
        title: "No Transactions Yet",
        message: "Add your first expense or import a bank alert."
    )
    .background(ColorTokens.background)
    .preferredColorScheme(.dark)
}
