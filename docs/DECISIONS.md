# Architecture Decision Records (ADRs)

## ADR-001: Deterministic `.xcodeproj` Generation via `xcodeproj` Ruby Gem

- **Date**: 2026-12-09
- **Status**: Accepted
- **Context**: Maintaining `.xcodeproj/project.pbxproj` by hand is error-prone,
  and `xcodegen` is not installed in the current environment, whereas the Ruby
  `xcodeproj` gem (v1.27.0) is available out of the box.
- **Decision**: Generate `WalletTrack.xcodeproj` with a reproducible Ruby script
  (`scripts/generate_xcodeproj.rb`) and commit the resulting `.xcodeproj`.
- **Consequences**: Contributors can regenerate the project cleanly without
  hand-editing UUIDs, and Xcode / GitHub Actions can build the committed project
  directly.

## ADR-002: Pure-Swift `WalletCore` Package Alongside iOS App Target

- **Date**: 2026-12-09
- **Status**: Accepted
- **Context**: SwiftUI and SwiftData require the iOS SDK in Xcode, while
  pure-Swift modules compile and run unit tests with `swift test` using only
  Swift Command Line Tools.
- **Decision**: Place shared pure-Swift utilities (starting with `AppLogger`)
  in `Packages/WalletCore` and link it to the `WalletTrack` iOS target.
- **Consequences**: Core logic and tests run locally in under a second via
  `swift test`, while full iOS UI/SwiftData builds are verified in Xcode and CI.

## ADR-003: WCAG AA Verified Asset Catalog Color Tokens

- **Date**: 2026-12-09
- **Status**: Accepted
- **Context**: Financial statuses (`income`, `expense`, `transfer`, `warning`)
  must remain legible in both light and dark appearances without relying on
  ad-hoc RGB literals.
- **Decision**: Define all semantic color sets in `Assets.xcassets` (`wt*`
  names) and verify every foreground/background pair against WCAG AA (>= 4.5:1)
  in `WalletCoreTests/ColorContrastTests.swift`.
- **Consequences**: Contrast regressions fail fast in local `swift test` runs.

## ADR-004: Pure-Swift `AmountDisplayFormatter` and `HapticsServicing` in `WalletCore`

- **Date**: 2026-12-09
- **Status**: Accepted
- **Context**: Formatting `Decimal` amounts, generating natural VoiceOver
  phrases (`"spent 1,250 rupees"`), and recording haptic events in tests should
  run locally without UIKit or Xcode.
- **Decision**: Host `AmountDisplayFormatter`, `HapticsServicing`, and
  `NoopHapticsService` in `WalletCore`, while keeping `UIKitHapticsService` and
  SwiftUI components in `WalletTrack/Core/DesignSystem`.
- **Consequences**: Core formatting and interaction logic run in milliseconds
  via `swift test`.

## ADR-005: Dependency-Free `ImageRenderer` Snapshot-Style Component Tests

- **Date**: 2026-12-09
- **Status**: Accepted
- **Context**: WalletTrack avoids unnecessary third-party packages while still
  verifying SwiftUI component rendering in light mode, dark mode, and large
  Dynamic Type sizes.
- **Decision**: Use SwiftUI's built-in `ImageRenderer` in `WalletTrackTests`
  to assert non-empty rendered `UIImage` output across schemes and sizes.
- **Consequences**: Zero external test dependencies; full UI rendering checks
  execute on Xcode and CI Simulator runs.
