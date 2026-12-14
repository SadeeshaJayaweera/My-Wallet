#if DEBUG
    import SwiftUI
    import WalletCore

    /// Debug-only catalog screen displaying every design token and UI component
    /// for visual inspection across light mode, dark mode, and Dynamic Type.
    struct DesignGalleryView: View {
        @State private var searchQuery = ""
        @State private var selectedCategory = "Groceries"
        @State private var showToast = false
        @State private var isLoadingButton = false

        private let haptics: HapticsServicing = UIKitHapticsService()

        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: SpacingTokens.lg) {
                    amountsSection
                    actionsSection
                    chipsAndBadgesSection
                    rowsAndProgressSection
                    feedbackSection
                }
                .padding(SpacingTokens.md)
            }
            .background(ColorTokens.background)
            .navigationTitle(String(localized: "ds.gallery.title"))
            .wtToast(isPresented: $showToast, message: "Sample toast triggered", style: .success)
        }

        private var amountsSection: some View {
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                SectionHeader("Amounts & Typography")
                WTCard {
                    VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                        AmountLabel(
                            amount: Decimal(1250),
                            currencyCode: "LKR",
                            kind: .expense,
                            font: TypographyTokens.amountHero
                        )
                        AmountLabel(amount: Decimal(5000), currencyCode: "LKR", kind: .income)
                        AmountLabel(amount: Decimal(350), currencyCode: "USD", kind: .transfer)
                    }
                }
            }
        }

        private var actionsSection: some View {
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                SectionHeader("Buttons & Search", actionTitle: "Toggle Load") {
                    isLoadingButton.toggle()
                }
                SearchField(text: $searchQuery)
                PrimaryButton(
                    "Trigger Toast",
                    systemImage: "bell.fill",
                    isLoading: isLoadingButton,
                    haptics: haptics
                ) {
                    showToast = true
                }
                SecondaryButton(
                    "Secondary Action",
                    systemImage: "doc.on.clipboard",
                    isDisabled: isLoadingButton,
                    haptics: haptics
                ) {}
            }
        }

        private var chipsAndBadgesSection: some View {
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                SectionHeader("Chips, Icons & Badges")
                HStack(spacing: SpacingTokens.sm) {
                    CategoryChip(
                        title: "Groceries",
                        systemImage: "cart.fill",
                        isSelected: selectedCategory == "Groceries",
                        haptics: haptics
                    ) {
                        selectedCategory = "Groceries"
                    }
                    CategoryChip(
                        title: "Travel",
                        systemImage: "tram.fill",
                        tint: ColorTokens.transfer,
                        isSelected: selectedCategory == "Travel",
                        haptics: haptics
                    ) {
                        selectedCategory = "Travel"
                    }
                }
                HStack(spacing: SpacingTokens.sm) {
                    CategoryIcon(systemImage: "fork.knife", tint: ColorTokens.expense)
                    WTBadge("Auto", variant: .income, systemImage: "bolt.fill")
                    WTBadge("Needs Review", variant: .warning)
                }
            }
        }

        private var rowsAndProgressSection: some View {
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                SectionHeader("Rows & Progress")
                WTCard {
                    VStack(spacing: SpacingTokens.sm) {
                        ListRow(
                            title: "Keells Super",
                            subtitle: "Groceries • Today",
                            systemImage: "cart.fill",
                            tint: ColorTokens.expense
                        ) {
                            AmountLabel(amount: Decimal(1250), currencyCode: "LKR", kind: .expense)
                        }
                        Divider()
                        HStack(spacing: SpacingTokens.md) {
                            ProgressRing(progress: 0.72, tint: ColorTokens.accent)
                            ProgressRing(progress: 0.92, tint: ColorTokens.warning)
                        }
                    }
                }
            }
        }

        private var feedbackSection: some View {
            VStack(alignment: .leading, spacing: SpacingTokens.sm) {
                SectionHeader("Empty & Loading States")
                WTCard {
                    VStack(spacing: SpacingTokens.md) {
                        ToastBanner(message: "80% of food budget reached", style: .warning)
                        LoadingSkeleton(height: SpacingTokens.lg)
                        WTEmptyState(
                            systemImage: "tray",
                            title: "No Items",
                            message: "Records added later appear here.",
                            actionTitle: "Add Entry"
                        ) {}
                    }
                }
            }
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

    #Preview("Accessibility XXXL") {
        NavigationStack {
            DesignGalleryView()
        }
        .environment(\.dynamicTypeSize, .accessibility3)
    }
#endif
