# WalletTrack 2.0 — Architecture

## Modular Layout
- **`WalletTrack/`** — iOS 17+ SwiftUI application target, SwiftData persistence (`@ModelActor`), `DesignSystem`, security lifecycle (`BiometricAuthService`, `PrivacyBlurModifier`, `KeychainStore`), commercial tier gating (`SubscriptionEntitlement`), App Intents, and 5-tab navigation (`Home`, `Activity`, `Insights`, `Wealth`, `Settings`).
- **`Packages/WalletCore/`** — Pure-Swift `Decimal`-backed domain snapshots, financial invariants, repositories, wealth/debt/FI/what-if calculators, Sri Lankan finance calculators, CSV/JSON `BackupArchive` v2, AES-256-GCM `BackupEncryptor`, and `BackupRestoreService`.
- **`Packages/WalletParser/`** — Modular SMS parsing pipeline with privacy-safe logging and user-configurable `ConfidenceScorer.threshold`.
- **`Packages/WalletIntelligence/`** — Pure-Swift anomaly detection (`SpendingAnomalyDetector`) and explainable 5-dimension `FinancialHealthScorer`.
- **`Packages/WalletForecasting/`** — Pure-Swift `CashFlowForecaster` with shortage warnings, explicit assumptions, and MAE backtesting.
- **`Packages/WalletAI/`** — Provider-independent `AIOrchestrator`, deterministic local assistant (`DeterministicLocalAIProvider`), `AIContextRedactor`, and consent enforcement.

## Status Distinction
- **Implemented & tested:** `WalletCore`, `WalletParser`, `WalletIntelligence`, `WalletForecasting`, `WalletAI`, `BackupArchive` v2 + encryption + restore service, `PersistenceState` fail-safe, `RootTabView` 5-tab shell.
- **Pending external decisions/credentials:** Backend-mediated Cloud AI provider, StoreKit 2 live product IDs & App Store Connect setup, legal policy URLs, additional sanitized bank SMS fixtures.
