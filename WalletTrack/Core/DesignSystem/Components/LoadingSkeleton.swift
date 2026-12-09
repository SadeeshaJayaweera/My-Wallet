import SwiftUI

/// Placeholder skeleton block pulsing smoothly unless Reduce Motion is enabled.
public struct LoadingSkeleton: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isHighlighted = false

    private let width: CGFloat?
    private let height: CGFloat
    private let cornerRadius: CGFloat

    /// Creates a skeleton placeholder bar with token defaults.
    public init(
        width: CGFloat? = nil,
        height: CGFloat = SpacingTokens.md,
        cornerRadius: CGFloat = RadiusTokens.sm
    ) {
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius
    }

    public var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(ColorTokens.textSecondary.opacity(activeOpacity))
            .frame(maxWidth: width == nil ? .infinity : width, minHeight: height, maxHeight: height)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(
                    .easeInOut(duration: AnimationTokens.shimmerDuration)
                        .repeatForever(autoreverses: true)
                ) {
                    isHighlighted = true
                }
            }
            .accessibilityLabel(String(localized: "ds.loading"))
            .accessibilityAddTraits(.updatesFrequently)
    }

    private var activeOpacity: Double {
        if reduceMotion {
            return ColorTokens.skeletonOpacity
        }
        return isHighlighted ? ColorTokens.skeletonOpacity : ColorTokens.tintedFillOpacity
    }
}

private struct LoadingSkeletonPreview: View {
    var body: some View {
        WTCard {
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                LoadingSkeleton(height: SpacingTokens.lg)
                LoadingSkeleton(
                    width: SpacingTokens.xxl * SpacingTokens.xxs,
                    height: SpacingTokens.md
                )
                LoadingSkeleton(height: SpacingTokens.md)
            }
        }
        .padding(SpacingTokens.md)
        .background(ColorTokens.background)
    }
}

#Preview("Light") {
    LoadingSkeletonPreview()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    LoadingSkeletonPreview()
        .preferredColorScheme(.dark)
}
