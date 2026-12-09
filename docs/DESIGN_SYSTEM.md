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
