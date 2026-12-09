import SwiftUI

/// Circular progress indicator used for budget consumption and savings goals.
public struct ProgressRing: View {
    private let progress: Double
    private let tint: Color
    private let showsPercentage: Bool
    private let accessibilityTitle: String

    @ScaledMetric(relativeTo: .body) private var diameter: CGFloat

    /// Creates a progress ring with clamping, percentage display, and VoiceOver label.
    public init(
        progress: Double,
        tint: Color = ColorTokens.accent,
        baseDiameter: CGFloat = SpacingTokens.ringDefaultDiameter,
        showsPercentage: Bool = true,
        accessibilityTitle: String = String(localized: "ds.progress")
    ) {
        self.progress = progress
        self.tint = tint
        self.showsPercentage = showsPercentage
        self.accessibilityTitle = accessibilityTitle
        _diameter = ScaledMetric(wrappedValue: baseDiameter, relativeTo: .body)
    }

    public var body: some View {
        let clamped = Self.clamp(progress)
        ZStack {
            Circle()
                .stroke(
                    tint.opacity(ColorTokens.tintedFillOpacity),
                    lineWidth: SpacingTokens.ringStroke
                )
            Circle()
                .trim(from: .zero, to: clamped)
                .stroke(
                    tint,
                    style: StrokeStyle(
                        lineWidth: SpacingTokens.ringStroke,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(Self.startAngleDegrees))
                .wtAnimation(AnimationTokens.slow, value: clamped)

            if showsPercentage {
                Text(Self.percentageText(for: clamped))
                    .font(TypographyTokens.amountCaption)
                    .foregroundStyle(ColorTokens.textPrimary)
            }
        }
        .frame(width: diameter, height: diameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityTitle)
        .accessibilityValue(Self.percentageText(for: clamped))
    }

    static let startAngleDegrees: Double = -90
    private static let percentMultiplier: Double = 100

    static func clamp(_ value: Double) -> Double {
        min(max(value, .zero), 1)
    }

    static func percentageText(for progress: Double) -> String {
        let clamped = clamp(progress)
        let percent = Int((clamped * percentMultiplier).rounded())
        return "\(percent)%"
    }
}

private struct ProgressRingPreview: View {
    var body: some View {
        HStack(spacing: SpacingTokens.lg) {
            ProgressRing(progress: 0.35, tint: ColorTokens.income, accessibilityTitle: "Savings")
            ProgressRing(
                progress: 0.82,
                tint: ColorTokens.warning,
                accessibilityTitle: "Food Budget"
            )
            ProgressRing(
                progress: 1.15,
                tint: ColorTokens.expense,
                accessibilityTitle: "Over Budget"
            )
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.surface)
    }
}

#Preview("Light") {
    ProgressRingPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ProgressRingPreview()
        .preferredColorScheme(.dark)
}
