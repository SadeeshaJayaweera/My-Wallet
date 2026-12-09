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
