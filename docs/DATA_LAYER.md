# WalletTrack Data Layer

## Architecture

The data layer separates pure-Swift domain types from SwiftData persistence:

- **`WalletCore` (`Packages/WalletCore`)**:
  - Value types: `CurrencyCode`, `Money` (`Decimal`-backed, never `Double`), `CurrencySettings`.
  - Domain snapshots: `AccountSnapshot`, `TransactionSnapshot`, `CategorySnapshot`, `TagSnapshot`, `BudgetSnapshot`, `GoalSnapshot`, `RecurringRuleSnapshot`, `ParsedMessageSnapshot`.
  - Repository protocols (`Sendable`, `async throws`) and `TransactionQuery` / `DateRangeFilter`.
  - Actor-backed `InMemory*Repository` implementations for fast, deterministic unit tests.
  - `DefaultSeedData` and `DataSeeder` for idempotent first-launch seeding.
- **`WalletTrack/Core/Data`**:
  - SwiftData `@Model` entities (`AccountModel`, `TransactionModel`, `CategoryModel`, `TagModel`, `BudgetModel`, `GoalModel`, `RecurringRuleModel`, `ParsedMessageModel`) with `toSnapshot()` and `update(from:)` mappers.
  - `WalletTrackSchemaV1` (`VersionedSchema`), `WalletTrackMigrationPlan` (`SchemaMigrationPlan`), and `ModelContainerFactory`.
  - `@ModelActor` `SwiftData*Repository` implementations.
  - `UserDefaultsCurrencySettingsStore` for user currency preferences.
- **`WalletTrack/App/AppDependencies.swift`**:
  - Wires `ModelContainer`, all 8 SwiftData repositories, `UserDefaultsCurrencySettingsStore`, and `DataSeeder`.
