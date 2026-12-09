import Foundation

/// RGB color triplet in normalized sRGB [0, 1] space used for WCAG checks.
public struct SRGBColor: Equatable, Sendable {
    /// Red channel in [0, 1].
    public let red: Double

    /// Green channel in [0, 1].
    public let green: Double

    /// Blue channel in [0, 1].
    public let blue: Double

    /// Creates an sRGB color value clamped to [0, 1].
    public init(red: Double, green: Double, blue: Double) {
        self.red = min(max(red, 0), 1)
        self.green = min(max(green, 0), 1)
        self.blue = min(max(blue, 0), 1)
    }

    /// Computes relative luminance according to WCAG 2.1.
    public var relativeLuminance: Double {
        let linearRed = linearize(red)
        let linearGreen = linearize(green)
        let linearBlue = linearize(blue)
        return 0.2126 * linearRed + 0.7152 * linearGreen + 0.0722 * linearBlue
    }

    private func linearize(_ channel: Double) -> Double {
        if channel <= 0.04045 {
            return channel / 12.92
        }
        return pow((channel + 0.055) / 1.055, 2.4)
    }
}

/// Computes WCAG 2.1 contrast ratios for foreground/background color pairs.
public enum ColorContrast {
    /// Minimum contrast ratio for normal-sized text under WCAG AA.
    public static let minimumAAContrast: Double = 4.5

    /// Computes the contrast ratio in [1, 21] between two sRGB colors.
    public static func ratio(foreground: SRGBColor, background: SRGBColor) -> Double {
        let l1 = foreground.relativeLuminance
        let l2 = background.relativeLuminance
        let lighter = max(l1, l2)
        let darker = min(l1, l2)
        return (lighter + 0.05) / (darker + 0.05)
    }
}
