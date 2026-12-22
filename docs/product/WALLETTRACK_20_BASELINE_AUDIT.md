# WalletTrack 2.0 — Baseline Audit

**Date:** 2026-12-22
**Audited Commit:** `3abf379` (`main`)
**CI Status at Baseline:** Passing ([Run 49561229431](https://github.com/SadeeshaJayaweera/My-Wallet/actions/runs/49561229431))
**Audit Scope:** Full repository structure, source inspection, persistence, security, financial correctness, export/backup, parser, settings, UI wiring, tests, and CI.

> This audit classifies every major feature strictly by what exists in source code today, not by claims in documentation.

---

## 1. Existing Architecture

WalletTrack is a native iOS 17+ SwiftUI + SwiftData application organized with two local Swift packages:

- **`WalletTrack/`** (iOS App Target)
  - `App/`: `WalletTrackApp.swift`, `AppDependencies.swift`, `RootTabView.swift`
  - `Core/Data/`: 8 SwiftData `@Model` types, 8 `@ModelActor` repositories, `WalletTrackSchemaV1`, `WalletTrackMigrationPlan`, `ModelContainerFactory`, `UserDefaultsCurrencySettingsStore`
  - `Core/DesignSystem/`: Semantic color/typography/spacing/radius/shadow/animation tokens, 14 reusable components, `UIKitHapticsService`, `DesignGalleryView` (DEBUG)
  - `Core/Logging/`: `WalletTrackLogger.swift` (`os.Logger` wrapper)
  - `Core/Notifications/`: `BudgetNotificationScheduler.swift`
  - `Core/Security/`: `BiometricAuthService.swift`, `KeychainStore.swift`, `PrivacyBlurModifier.swift`
  - `Features/`: Views and ViewModels for Accounts, Analytics, Budgets, Categories, Ingestion, Onboarding, Recurring, Review, Settings, Transactions, Widgets
  - `Resources/`: `Assets.xcassets` (light/dark semantic colors), `Localizable.xcstrings`, `PrivacyInfo.xcprivacy`
- **`Packages/WalletCore/`** (Pure-Swift Domain & Business Logic Package)
  - Domain snapshots (`Money`, `CurrencyCode`, `AccountSnapshot`, `TransactionSnapshot`, `CategoryAndTagSnapshots`, `BudgetAndGoalSnapshots`, `RecurringRuleSnapshot`, `ParsedMessageSnapshot`, `CurrencySettings`)
  - Calculators/Engines (`AccountBalanceCalculator`, `AccountReconciler`, `NetWorthCalculator`, `AnalyticsAggregator`, `SpendingInsightsEngine`, `BudgetAndGoalCalculators`, `EnvelopeBudgetCalculator`, `GoalProjectionCalculator`, `CategoryMerger`, `CurrencyConverter`, `TransactionExporter`, `MessageDeduplicator`, `RecurringRuleEngine`, `UpcomingBillsCalculator`, `MerchantCategoryRuleEngine`, `SharedExpenseSplitter`, `SplitTransactionAllocator`, `TransactionDayGroup`, `TransactionUndoBuffer`, `TransactionValidator`)
  - Repository protocols + `InMemory*` test implementations + `DataSeeder`
  - 36 test files (64 tests across 35 suites at last local run)
- **`Packages/WalletParser/`** (Pure-Swift SMS Parsing Package)
  - `MessageNormalizer`, `MessageClassifier`, `TemplateRegistry`, `AmountExtractor`, `DirectionDetector`, `AccountHintExtractor`, `BalanceExtractor`, `MerchantExtractor`, `ReferenceExtractor`, `DateExtractor`, `ConfidenceScorer`, `ParserLogger`, `WalletMessageParser`
  - 10+ test files (21 tests across 10 suites at last local run)
- **`WalletTrackTests/` & `WalletTrackUITests/`**: ViewModel, SwiftData repository, DesignSystem, and UI test targets executed in GitHub Actions CI (`macos-15`).
- **Tooling & CI**: `.swiftformat`, `.swiftlint.yml`, `scripts/generate_xcodeproj.rb`, `scripts/lint.sh`, `scripts/test.sh`, `.github/workflows/ci.yml`.

---

## 2. Existing Functionality Classification

| Area / Feature | Status | Evidence & Notes |
| --- | --- | --- |
| SwiftPM `WalletCore` domain models & calculators | **Fully implemented and tested** | `Money` uses `Decimal`; 36 test files pass in CI. |
| SwiftPM `WalletParser` SMS engine | **Implemented but insufficiently tested** | Complete modular pipeline in `WalletMessageParser.swift`; 21 tests exist, but `autoAcceptThreshold` is hardcoded (`0.80`) and bank coverage needs expanded real sanitized fixtures. |
| SwiftData schema & `@ModelActor` repositories | **Implemented but insufficiently tested** | 8 models & repositories compile and pass CI tests; `SwiftDataTransactionRepository` fetches all rows into memory before filtering. |
| DesignSystem tokens & reusable components | **Fully implemented and tested** | 14 components + light/dark semantic asset colors + DesignSystem tests pass in CI. |
| Manual transaction ViewModels & undo | **Fully implemented and tested** | `TransactionsListViewModel` (including `undoDelete()` pagination fix at `3abf379`) and `TransactionEditorViewModel` tested. |
| Root tab navigation (`RootTabView`) | **UI-only / Incomplete** | `tab.overview`, `tab.transactions`, and `tab.wallets` render `PlaceholderTabView` (`ContentUnavailableView`). Only `SettingsRootView` is wired. |
| Persistent store initialization (`WalletTrackApp`) | **Broken (Data Safety Risk)** | Silently falls back to `AppDependencies(inMemory: true)` when persistent store initialization fails. |
| Export CSV & JSON (`ExportAndBackupView`) | **UI-only / Mock implementation** | Buttons only set `lastExportMessage = "CSV export ready."` / `"BackupArchive JSON ready."`. No `TransactionExporter` call, file creation, or Share Sheet. |
| Backup & Restore (`TransactionExporter.BackupArchive`) | **Partially implemented** | Encodes/decodes unencrypted JSON of only `accounts`, `categories`, `transactions`. Missing `tags`, `budgets`, `goals`, `recurringRules`, `parsedMessages`, settings, encryption, checksum, preview, rollback, and duplicate detection. |
| Settings (`SettingsView`) | **UI-only implementation** | 10 `@AppStorage("wallettrack.*")` keys exist, but are not enforced in app lifecycle, parser, security, or notifications. |
| Security (`BiometricAuthService`, `KeychainStore`, `PrivacyBlurModifier`) | **Partially implemented** | Services exist and compile, but biometric lock and privacy blur are not attached to `WalletTrackApp` or `RootTabView`. No encrypted backup key management. |
| SMS App Intent (`LogTransactionFromMessageIntent`) | **Mock / Stub implementation** | `perform()` does not call `WalletMessageParser` or save to SwiftData; returns a static dialog string. |
| Quick Add Widget Intent (`QuickAddTransactionIntent`) | **Broken / Stub implementation** | Uses `Double` for `amount` (violates `Decimal` rule) and `perform()` is a no-op. |
| `EnvelopeBudgetView`, `SinkingFundsView`, `SharedExpensesView` | **UI-only implementation** | Accept raw arrays via `init` with no repository/ViewModel integration. `SinkingFundsView` and `SharedExpensesView` hardcode `"LKR"`. |
| `CashflowCalendarView` | **UI-only implementation** | Static `DatePicker` showing `"Tap any day to inspect"` with no transaction data. |
| `ReceiptOCRService` | **Partially implemented** | Calls Apple `Vision` (`VNRecognizeTextRequest`), but is not wired to transaction creation or parsed amount extraction UI. |
| Database migrations (`WalletTrackMigrationPlan`) | **Documented / Scaffold only** | Contains only `WalletTrackSchemaV1` and `stages: []`. |
| Financial Intelligence (`WalletIntelligence`) | **Missing** | Only basic `SpendingInsightsEngine` and `MerchantCategoryRuleEngine` exist inside `WalletCore`. No anomaly detection, subscription intelligence, or financial health score. |
| Predictive Forecasting (`WalletForecasting`) | **Missing** | Only basic `GoalProjectionCalculator` and `UpcomingBillsCalculator` exist. No 7/30/90-day cashflow forecasting or backtesting. |
| Hybrid AI Platform (`WalletAI`) | **Missing** | Not yet created. |
| Advanced Wealth (Debt, Assets, FI, What-If) | **Missing** | Only basic `NetWorthCalculator` exists. |
| Commercial Infrastructure (StoreKit 2, Paywall, Legal) | **Missing** | Not yet created. |

---

## 3. Critical Findings

### 3.1 Data Safety Risks (HIGH)
1. **Silent in-memory fallback (`WalletTrackApp.swift:14-23`)**: If persistent SwiftData initialization fails (e.g., disk full, corrupted store, migration error), the app silently switches to an in-memory container. Users can record transactions that vanish permanently on app exit.
2. **Incomplete, unencrypted backup archive (`TransactionExporter.swift:4-23`)**: Omits 5 entity types (`tags`, `budgets`, `goals`, `recurringRules`, `parsedMessages`) and settings. No cryptographic encryption, integrity hash, restore preview, or atomic rollback.
3. **Fake export confirmation (`ExportAndBackupView.swift:12-17`)**: Claims `"CSV export ready."` and `"BackupArchive JSON ready."` without generating or exporting any file.

### 3.2 Financial Correctness Risks (HIGH)
1. **`QuickAddTransactionIntent.swift:13`**: Uses `Double` for `amount` instead of `Decimal`/minor units.
2. **Missing transaction semantics (`TransactionSnapshot.swift`)**: Lacks `.refund`, `.reversal`, `.adjustment` kinds, transaction lifecycle status (`pending`/`confirmed`/`reversed`), original currency/amount + exchange-rate snapshot, `refundOfTransactionID`, and persisted split allocations.
3. **Missing account types (`AccountSnapshot.swift`)**: Only `.cash`, `.bank`, `.card`, `.eWallet` exist. Missing savings/current distinction, foreign currency, fixed deposit, investment, and loan accounts.
4. **Hardcoded currency display**: `SinkingFundsView.swift` and `SharedExpensesView.swift` hardcode `"LKR"` literals instead of using `CurrencyCode` / `AmountLabel`.
5. **Single-currency net worth filtering**: `AccountBalanceCalculator.netWorth` silently drops non-matching currencies instead of converting with explicit exchange rates.

### 3.3 Security & Privacy Findings (HIGH)
1. **Unenforced security controls**: `BiometricAuthService` and `PrivacyBlurModifier` exist but are never invoked by `WalletTrackApp` or `RootTabView`. The `wallettrack.biometricLockEnabled` and `wallettrack.privacyBlurEnabled` toggles have zero runtime effect.
2. **Hardcoded parser threshold**: `ConfidenceScorer.autoAcceptThreshold = 0.80` is a static constant disconnected from `wallettrack.autoAcceptThreshold`.
3. **No backup encryption**: Backups are plain JSON with no `CryptoKit` AEAD encryption or Keychain-protected key.
4. **Missing security documentation**: `docs/security/THREAT_MODEL.md`, `DATA_FLOW.md`, `AI_PRIVACY_POLICY.md`, and `BACKUP_SECURITY.md` do not exist yet.

### 3.4 Performance & Scaling Risks (MEDIUM)
1. **`SwiftDataTransactionRepository.filteredSnapshots(for:)`**: Fetches every `TransactionModel` row from SQLite into memory and filters in Swift before applying `offset`/`limit`. This will become a bottleneck at 10,000–50,000 transactions.

### 3.5 Technical Debt & Navigation Gaps (MEDIUM)
1. **`RootTabView.swift`**: 3 of 4 primary tabs render `PlaceholderTabView`, leaving implemented feature screens unreachable from the main app.
2. **Disconnected `@AppStorage` keys**: 10 settings keys in `SettingsView.swift` are not backed by a centralized, testable settings store.
3. **Duplicate / stubbed App Intents**: `LogTransactionFromMessageIntent` does not invoke `WalletMessageParser`.
4. **Missing `docs/architecture/`, `docs/adr/`, `docs/security/`, `docs/testing/`, `docs/releases/`** structure aligned to WalletTrack 2.0.

### 3.6 Testing & CI Findings
- GitHub Actions CI (`macos-15`) runs SwiftFormat, SwiftLint, `WalletCore` SwiftPM tests, and `xcodebuild test` for the iOS Simulator and currently passes (`Run 49561229431`).
- Note: `.github/workflows/ci.yml` runs `WalletCore` SwiftPM tests; confirm `WalletParser` SwiftPM tests are also run explicitly in CI (they run via `./scripts/test.sh` locally).
- Missing test suites: persistence failure/recovery tests, encrypted backup/restore/tamper tests, migration tests from V1 -> V2+, parser threshold calibration tests, security lifecycle tests, and 50k-transaction SwiftData query benchmarks.

---

## 4. What Should Be Preserved

- Existing SwiftUI + SwiftData + SwiftPM architecture.
- `WalletCore` pure-Swift `Decimal`-backed `Money` and domain calculators.
- `WalletParser` modular SMS parsing pipeline and privacy-safe `ParserLogger`.
- `DesignSystem` tokens, components, and light/dark semantic Asset Catalog colors.
- Existing `@ModelActor` SwiftData repository pattern and `InMemory*` test doubles.
- Existing GitHub Actions CI quality gates (`swiftformat`, `swiftlint`, tests).

---

## 5. Dependency-Aware Implementation Roadmap

1. **Phase 0 — Reliability & Existing Functionality (`phase/18-reliability`)** *(Immediate)*
   - Eliminate silent in-memory fallback in `WalletTrackApp` with explicit `PersistenceState` + recovery UI.
   - Make `ConfidenceScorer.autoAcceptThreshold` configurable and validate bounds (`0.50...0.99`), wired to `WalletMessageParser` and settings.
   - Complete `BackupArchive` v2 (all domain entities + settings + integrity SHA-256 + `CryptoKit` AES-GCM encryption) and real export/restore/preview/rollback services in `WalletCore`.
   - Wire `ExportAndBackupView` to real `TransactionExporter` + Share Sheet + error handling (no fake messages).
   - Enforce `BiometricAuthService` and `PrivacyBlurModifier` in `WalletTrackApp` / `RootTabView` via centralized `AppSettingsStore`.
   - Fix `QuickAddTransactionIntent` (`Double` -> validated string/Decimal) and wire `LogTransactionFromMessageIntent` to `WalletMessageParser`.
   - Add `docs/security/THREAT_MODEL.md`, `DATA_FLOW.md`, `BACKUP_SECURITY.md`.
2. **Phase 1 — Financial Domain Engine (`phase/19-architecture`)**
   - Expand `TransactionKind` (`.refund`, `.reversal`, `.adjustment`), status, currency conversion metadata, and split invariants.
   - Expand `AccountType` (savings, current, cash, credit card, debit card, foreign currency, fixed deposit, investment, loan).
   - Add `WalletTrackSchemaV2` and tested V1 -> V2 migration stage.
   - Push query predicates into `FetchDescriptor` in `SwiftDataTransactionRepository`.
3. **Phase 2 — Premium Dashboard & Navigation (`phase/20-experience`)**
   - Replace `PlaceholderTabView` in `RootTabView` with real 5-tab navigation (Home, Activity, Insights, Wealth, Settings).
   - Wire `EnvelopeBudgetView`, `SinkingFundsView`, `SharedExpensesView`, and `CashflowCalendarView` to live ViewModels/repositories and remove hardcoded `"LKR"`.
4. **Phase 3 — Financial Intelligence Engine (`WalletIntelligence`)**
5. **Phase 4 — Predictive Financial Engine (`WalletForecasting`)**
6. **Phase 5 — Hybrid AI Platform (`WalletAI`)**
7. **Phase 6 — Advanced Wealth Management**
8. **Phase 7 — Sri Lankan Financial Intelligence**
9. **Phase 8 — Apple Ecosystem**
10. **Phase 9 — Commercial Infrastructure (StoreKit 2)**

---

## 6. Proposed Phase 0 Implementation Sequence

1. `feat(persistence): add explicit PersistenceState and prevent silent in-memory fallback`
2. `feat(parser): make ConfidenceScorer auto-accept threshold configurable with bounds validation`
3. `feat(settings): add AppSettingsStore bridging UserDefaults/AppStorage for parser, security, and UI`
4. `feat(backup): upgrade BackupArchive v2 with full entity coverage, SHA-256 checksum, and AES-GCM encryption`
5. `feat(export): wire ExportAndBackupView to real CSV/JSON export, encryption, restore preview, and Share Sheet`
6. `feat(security): enforce biometric app lock and privacy blur in app lifecycle`
7. `fix(intents): wire LogTransactionFromMessageIntent to WalletMessageParser and remove Double from QuickAddTransactionIntent`
8. `docs(security): add THREAT_MODEL.md, DATA_FLOW.md, and BACKUP_SECURITY.md`
9. `test(reliability): add unit tests for threshold config, BackupArchive v2 encryption/tamper/restore, and persistence state`

---

## 7. Items Requiring Human Decisions

- **Cloud AI Provider & Backend**: Which backend/provider should mediate optional cloud AI requests in Phase 5 (no API keys will be embedded in iOS)?
- **StoreKit 2 Pricing & Products**: Confirm monthly/annual pricing, free-trial length, and exact LKR/USD product IDs before Phase 9.
- **Legal Documents**: Real Privacy Policy and Terms of Service URLs/text before App Store submission.
- **Real Sanitized Bank SMS Samples**: Additional masked samples for banks not yet covered in `WalletParser` fixtures.
- **App Store Signing & Publishing**: Paid Apple Developer signing credentials and manual approval before any release/TestFlight upload.
