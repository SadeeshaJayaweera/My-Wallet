# WalletTrack Design System

The WalletTrack Design System lives under `WalletTrack/Core/DesignSystem/` and
provides light/dark semantic tokens, accessible SwiftUI components, haptic
abstractions, and a debug-only `DesignGalleryView`.

## Design Tokens

- **Colors (`ColorTokens`)**: Backed by light/dark Asset Catalog color sets
  (`wtBackground`, `wtSurface`, `wtTextPrimary`, `wtTextSecondary`,
  `wtIncomeGreen`, `wtExpenseRed`, `wtTransferBlue`, `wtWarning`, `AccentColor`).
  Every foreground/background pair is mathematically verified against WCAG AA
  (>= 4.5:1) via `ColorContrastTests`.
- **Typography (`TypographyTokens`)**: Built strictly on Dynamic Type styles
  plus `.monospacedDigit()` amount variants (`amountHero`, `amountTitle`,
  `amountBody`, `amountCaption`).
- **Spacing (`SpacingTokens`)**: 4pt grid (`xxs = 4` through `xxl = 48`),
  `minTapTarget = 44`, stroke widths, and `ringDefaultDiameter = 64`.
- **Radii & Elevation (`RadiusTokens`, `ShadowTokens`)**: `sm = 6`, `md = 12`,
  `lg = 16`, `pill = 999`, plus scheme-adaptive card and floating shadows.
- **Motion (`AnimationTokens`)**: `quick`, `standard`, `slow`, `shimmer`, and
  `.wtAnimation(...)` which automatically disables motion under Reduce Motion.

## Component Catalog

| Component | Purpose | Accessibility & Motion |
| --- | --- | --- |
| `WTCard` | Elevated surface container | Optional combined accessibility label |
| `AmountLabel` | `Decimal` money display | Monospaced digits; spoken VoiceOver (`"spent 1,250 rupees"`) |
| `CategoryChip` | Selectable category pill | `44pt` min height; `.isSelected` trait; Reduce Motion |
| `CategoryIcon` | Scaled circular SF Symbol badge | `@ScaledMetric` sizing; decorative or labeled |
| `WTEmptyState` | Empty-list placeholder + CTA | Centered multiline Dynamic Type; `44pt` action button |
| `PrimaryButton` | Primary full-width CTA | `44pt` min height; loading state; haptics |
| `SecondaryButton` | Outlined secondary action | `44pt` min height; high-contrast border |
| `SectionHeader` | Section heading + optional link | `.isHeader` trait; `44pt` trailing action target |
| `ListRow` | Transaction/settings row | `44pt` min height; combined VoiceOver element |
| `ProgressRing` | Circular budget/goal progress | Clamped `0...100%`; `@ScaledMetric`; Reduce Motion |
| `WTBadge` | Semantic status tag | WCAG AA foreground/tint; combined label |
| `SearchField` | Search input with clear button | `44pt` clear button; localized labels |
| `ToastBanner` | Non-blocking status overlay | `.wtToast(...)` auto-dismiss + Reduce Motion |
| `LoadingSkeleton` | Loading placeholder bar | Pulsing shimmer disabled under Reduce Motion |

## Accessibility Checklist

- All interactive controls meet or exceed `SpacingTokens.minTapTarget` (44 pt).
- Every DesignSystem Swift file includes `#Preview("Light")` and `#Preview("Dark")`.
- `DesignGalleryView` is compiled exclusively inside `#if DEBUG` builds.
