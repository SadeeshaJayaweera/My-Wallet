#if DEBUG
    import SwiftUI

    /// Debug-only catalog screen displaying every design token and UI component
    /// for visual inspection across light mode, dark mode, and Dynamic Type.
    struct DesignGalleryView: View {
        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: SpacingTokens.lg) {
                    SectionHeader(String(localized: "ds.gallery.title"))
                    WTCard {
                        Text(String(localized: "app.title"))
                            .font(TypographyTokens.headline)
                            .foregroundStyle(ColorTokens.textPrimary)
                    }
                }
                .padding(SpacingTokens.md)
            }
            .background(ColorTokens.background)
            .navigationTitle(String(localized: "ds.gallery.title"))
        }
    }

    #Preview("Light") {
        NavigationStack {
            DesignGalleryView()
        }
        .preferredColorScheme(.light)
    }

    #Preview("Dark") {
        NavigationStack {
            DesignGalleryView()
        }
        .preferredColorScheme(.dark)
    }
#endif
