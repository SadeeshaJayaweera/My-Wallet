# WalletTrack Architecture

## High-Level Design

WalletTrack follows **MVVM + Repository** with protocol-driven dependency
injection and feature-based module boundaries:

- `WalletTrack/App/`: App entry point, SwiftData `ModelContainer`, root tabs.
- `WalletTrack/Core/`: Shared logging, formatting, design tokens, protocols.
- `WalletTrack/Features/`: Feature modules (Transactions, Accounts, Budgets,
  Analytics, Settings).
- `WalletTrack/Resources/`: Asset Catalog and String Catalog (`Localizable`).
- `Packages/WalletCore/`: Pure-Swift package (no UI/SwiftData dependencies)
  for `AppLogger`, `Decimal` money types, and shared domain logic.

## Core Engineering Rules

- **Money precision**: Stored strictly as `Decimal` (or integer minor units).
  Never `Double`.
- **No singletons**: Inject protocol dependencies at composition roots.
- **Testability**: Pure domain and parser logic live in Swift Packages so
  they run fast via `swift test` locally and on CI.
