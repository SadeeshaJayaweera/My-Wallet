import Testing
import WalletCore

@Suite("ColorContrast WCAG AA Tests")
struct ColorContrastTests {
    private let lightBackground = SRGBColor(red: 0.969, green: 0.973, blue: 0.980)
    private let lightSurface = SRGBColor(red: 1.000, green: 1.000, blue: 1.000)
    private let darkBackground = SRGBColor(red: 0.051, green: 0.067, blue: 0.090)
    private let darkSurface = SRGBColor(red: 0.086, green: 0.106, blue: 0.133)

    @Test
    func lightPaletteMeetsWCAGAA() {
        let foregrounds = [
            SRGBColor(red: 0.067, green: 0.094, blue: 0.153),
            SRGBColor(red: 0.294, green: 0.333, blue: 0.388),
            SRGBColor(red: 0.082, green: 0.478, blue: 0.247),
            SRGBColor(red: 0.784, green: 0.118, blue: 0.118),
            SRGBColor(red: 0.114, green: 0.306, blue: 0.847),
            SRGBColor(red: 0.573, green: 0.251, blue: 0.055),
            SRGBColor(red: 0.067, green: 0.490, blue: 0.525)
        ]

        for fg in foregrounds {
            #expect(
                ColorContrast.ratio(foreground: fg, background: lightBackground)
                    >= ColorContrast.minimumAAContrast
            )
            #expect(
                ColorContrast.ratio(foreground: fg, background: lightSurface)
                    >= ColorContrast.minimumAAContrast
            )
        }
    }

    @Test
    func darkPaletteMeetsWCAGAA() {
        let foregrounds = [
            SRGBColor(red: 0.976, green: 0.980, blue: 0.984),
            SRGBColor(red: 0.612, green: 0.639, blue: 0.686),
            SRGBColor(red: 0.290, green: 0.871, blue: 0.502),
            SRGBColor(red: 0.973, green: 0.443, blue: 0.443),
            SRGBColor(red: 0.376, green: 0.647, blue: 0.980),
            SRGBColor(red: 0.984, green: 0.749, blue: 0.141),
            SRGBColor(red: 0.145, green: 0.710, blue: 0.620)
        ]

        for fg in foregrounds {
            #expect(
                ColorContrast.ratio(foreground: fg, background: darkBackground)
                    >= ColorContrast.minimumAAContrast
            )
            #expect(
                ColorContrast.ratio(foreground: fg, background: darkSurface)
                    >= ColorContrast.minimumAAContrast
            )
        }
    }
}
