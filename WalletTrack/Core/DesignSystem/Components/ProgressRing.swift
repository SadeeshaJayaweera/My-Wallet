import SwiftUI

/// Circular progress indicator used for budget consumption and savings goals.
public struct ProgressRing: View {
    private let progress: Double
    private let tint: Color
    private let diameter: CGFloat

    /// Creates a progress ring with Reduce Motion-aware stroke animation.
    public init(
        progress: Double,
        tint: Color = ColorTokens.accent,
        diameter: CGFloat = SpacingTokens.xxl + SpacingTokens.md
    ) {
        self.progress = progress
        self.tint = tint
        self.diameter = diameter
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
        }
        .frame(width: diameter, height: diameter)
    }

    static let startAngleDegrees: Double = -90

    static func clamp(_ value: Double) -> Double {
        min(max(value, .zero), 1)
    }
}

#Preview("Light") {
    ProgressRing(progress: 0.68, tint: ColorTokens.accent)
        .padding(SpacingTokens.md)
        .background(ColorTokens.surface)
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ProgressRing(progress: 0.68, tint: ColorTokens.accent)
        .padding(SpacingTokens.md)
        .background(ColorTokens.surface)
        .preferredColorScheme(.dark)
}
