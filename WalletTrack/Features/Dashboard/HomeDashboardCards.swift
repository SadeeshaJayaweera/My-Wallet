import SwiftUI
import WalletCore
import WalletForecasting
import WalletIntelligence

/// Hero net worth gradient card with assets, liabilities, and savings rate badge.
struct HeroNetWorthCard: View {
    let currencyCode: String
    let netWorth: Decimal
    let assetsTotal: Decimal
    let liabilitiesTotal: Decimal
    let savingsRatePercent: Decimal?
    let isLoading: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: SpacingTokens.md) {
            HStack {
                Text("Total Net Worth")
                    .font(TypographyTokens.subheadline)
                    .foregroundStyle(.white.opacity(0.88))
                Spacer()
                if let savingsRatePercent {
                    let rounded = Int(
                        NSDecimalNumber(decimal: savingsRatePercent).doubleValue.rounded()
                    )
                    Text("\(rounded)% saved")
                        .font(TypographyTokens.caption.weight(.semibold))
                        .padding(.horizontal, SpacingTokens.xs)
                        .padding(.vertical, SpacingTokens.xxs)
                        .background(.white.opacity(0.22))
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
            }

            if isLoading {
                LoadingSkeleton(height: 36, cornerRadius: RadiusTokens.sm)
            } else {
                Text("\(currencyCode) \(formattedDecimal(netWorth))")
                    .font(TypographyTokens.amountHero)
                    .foregroundStyle(.white)
                    .minimumScaleFactor(TypographyTokens.amountMinimumScaleFactor)
                    .lineLimit(1)
                    .accessibilityLabel("Net worth \(currencyCode) \(formattedDecimal(netWorth))")
            }

            HStack(spacing: SpacingTokens.lg) {
                metricColumn(title: "Assets", value: assetsTotal)
                metricColumn(title: "Liabilities", value: liabilitiesTotal)
                Spacer()
            }
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [ColorTokens.accent, ColorTokens.transfer],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.lg))
        .accessibilityElement(children: .combine)
    }

    private func metricColumn(title: String, value: Decimal) -> some View {
        VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
            Text(title)
                .font(TypographyTokens.caption)
                .foregroundStyle(.white.opacity(0.75))
            Text("\(currencyCode) \(formattedDecimal(value))")
                .font(TypographyTokens.amountCaption.weight(.semibold))
                .foregroundStyle(.white)
        }
    }

    private func formattedDecimal(_ value: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: value as NSDecimalNumber) ?? "\(value)"
    }
}

/// Side-by-side bento summary of monthly income and expenses.
struct CashFlowBentoRow: View {
    let currencyCode: String
    let monthlyIncome: Decimal
    let monthlyExpense: Decimal

    var body: some View {
        HStack(spacing: SpacingTokens.sm) {
            WTCard(accessibilityLabel: "Monthly income") {
                VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                    Label("Income", systemImage: "arrow.down.left.circle.fill")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.income)
                    AmountLabel(
                        amount: monthlyIncome,
                        currencyCode: currencyCode,
                        kind: .income,
                        font: TypographyTokens.amountTitle
                    )
                }
            }

            WTCard(accessibilityLabel: "Monthly expenses") {
                VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                    Label("Expenses", systemImage: "arrow.up.right.circle.fill")
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.expense)
                    AmountLabel(
                        amount: monthlyExpense,
                        currencyCode: currencyCode,
                        kind: .expense,
                        font: TypographyTokens.amountTitle
                    )
                }
            }
        }
    }
}

/// Explainable Financial Health Score card powered by `WalletIntelligence`.
struct FinancialHealthCard: View {
    let report: FinancialHealthReport

    var body: some View {
        WTCard {
            HStack(spacing: SpacingTokens.md) {
                ProgressRing(
                    progress: Double(report.overallScore) / 100.0,
                    tint: report.overallScore >= 75 ? ColorTokens.income : ColorTokens.warning,
                    baseDiameter: 56,
                    accessibilityTitle: "Financial health score"
                )
                VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                    HStack {
                        Text("Financial Health")
                            .font(TypographyTokens.headline)
                            .foregroundStyle(ColorTokens.textPrimary)
                        Spacer()
                        WTBadge(
                            report.overallScore >= 75 ? "Healthy" : "Improve",
                            variant: report.overallScore >= 75 ? .income : .warning
                        )
                    }
                    Text(summaryText)
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                        .lineLimit(2)
                }
            }
        }
    }

    private var summaryText: String {
        if let firstTip = report.recommendations.first { return firstTip }
        if let warning = report.missingDataWarnings.first { return warning }
        return "Strong savings, budget, and cash-flow balance."
    }
}

/// 30-day cash-flow forecast card powered by `WalletForecasting`.
struct CashFlowForecastCard: View {
    let currencyCode: String
    let forecast: CashFlowForecastResult

    var body: some View {
        WTCard {
            VStack(alignment: .leading, spacing: SpacingTokens.xs) {
                HStack {
                    Text("\(forecast.horizonDays)-Day Forecast")
                        .font(TypographyTokens.headline)
                        .foregroundStyle(ColorTokens.textPrimary)
                    Spacer()
                    WTBadge(
                        forecast.potentialShortage ? "Shortage Risk" : "Estimate",
                        variant: forecast.potentialShortage ? .expense : .neutral
                    )
                }
                AmountLabel(
                    amount: forecast.projectedEndBalance,
                    currencyCode: currencyCode,
                    kind: forecast.projectedEndBalance >= 0 ? .neutral : .expense,
                    font: TypographyTokens.amountTitle
                )
                Text(forecast.assumptions)
                    .font(TypographyTokens.caption)
                    .foregroundStyle(ColorTokens.textSecondary)
                    .lineLimit(2)
            }
        }
    }
}

/// Compact quick-action tile used on the Home dashboard action row.
struct QuickActionTile: View {
    let title: String
    let systemImage: String

    var body: some View {
        VStack(spacing: SpacingTokens.xxs) {
            Image(systemName: systemImage)
                .font(TypographyTokens.titleSmall)
                .foregroundStyle(ColorTokens.accent)
            Text(title)
                .font(TypographyTokens.caption.weight(.medium))
                .foregroundStyle(ColorTokens.textPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, minHeight: SpacingTokens.minTapTarget + SpacingTokens.md)
        .background(ColorTokens.surface)
        .clipShape(RoundedRectangle(cornerRadius: RadiusTokens.md))
    }
}
