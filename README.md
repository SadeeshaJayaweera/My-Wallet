# WalletTrack (My-Wallet)

**WalletTrack** is a production-grade, 100% offline-first personal expense and wallet tracker for iOS 17+.

## Vision

Keep full ownership of your financial data on-device while automatically capturing debit and credit alerts via Apple Shortcuts Personal Automations and App Intents, with Share Sheet, clipboard, Receipt OCR, and fast manual entry fallbacks.

## What's Included

- **Automatic SMS Alert Capture (`WalletParser`)**: Pure-Swift parsing engine with normalization, OTP/promo/failed-alert rejection, multi-format currency extraction (`LKR`, `Rs.`, `USD`, `INR`, `EUR`, `GBP`), Sri Lankan & international bank templates (`COMBANK`, `SAMPATH`, `HNB`, `BOC`, `FRIMI`), confidence scoring, and a redacting `os.Logger`.
- **Ingestion & Review Inbox**: `LogTransactionFromMessageIntent` (Apple Shortcuts), `ShortcutsAutomationGuideView`, `PasteMessageSheet`, `MessageDeduplicator`, `ReviewInboxView` with one-tap confirm/bulk-confirm, and `MerchantCategoryRuleEngine` with auto-learning (`SmartRulesView`).
- **Multi-Wallet, Net Worth & Reconciliation**: Cash, bank, card, and e-wallet accounts (`AccountsListView`), `AccountBalanceCalculator`, `AccountReconciler`, and `NetWorthView` (Assets vs. Liabilities + Credit Card Utilization).
- **Transactions, Splits & Receipt OCR**: Manual add/edit/delete, amount keypad, undo buffer, `SplitTransactionAllocator` for multi-category splits, `SharedExpenseSplitter` (`SharedExpensesView`), and on-device `Vision` `ReceiptOCRService`.
- **Budgets, Envelopes & Sinking Funds**: Monthly/weekly category budgets with rollover and `80%`/`100%` alerts (`BudgetsAndGoalsView`), zero-based `EnvelopeBudgetView` ("Ready to Assign"), `SinkingFundsView`, and `GoalProjectionCalculator`.
- **Analytics & Cashflow Calendar**: Swift Charts category breakdown, income vs. expense cashflow, top merchants (`AnalyticsView`), `SpendingInsightsEngine` (daily burn rate & projections), and `CashflowCalendarView`.
- **Recurring Bills & Subscriptions**: `RecurringRuleEngine`, `SubscriptionDetector`, `UpcomingBillsCalculator` (`UpcomingBillsView`), and scheduled local bill reminders.
- **Widgets, Notifications & Security**: `TodaySpendWidgetView`, `QuickAddTransactionIntent`, interactive `BudgetNotificationScheduler` (`Confirm`/`Edit` actions), `BiometricAuthService` (Face ID/passcode), `KeychainStore`, `PrivacyBlurModifier`, and `PrivacyInfo.xcprivacy`.
- **Export, Backup & Multi-Currency**: RFC 4180 CSV export, versioned JSON `BackupArchive` (`ExportAndBackupView`), and `CurrencyConverter`.

## Screenshots

| Home | Transactions | Analytics |
| --- | --- | --- |
| ![Home](docs/screenshots/home.jpg) | ![Transactions](docs/screenshots/transactions.jpg) | ![Analytics](docs/screenshots/analytics.jpg) |

| Net Worth | Upcoming Bills | Export & Backup |
| --- | --- | --- |
| ![Net Worth](docs/screenshots/networth.jpg) | ![Upcoming Bills](docs/screenshots/bills.jpg) | ![Export & Backup](docs/screenshots/backup.jpg) |

| Envelope Budgeting | Sinking Funds | Smart Merchant Rules |
| --- | --- | --- |
| ![Envelope Budgeting](docs/screenshots/envelopes.jpg) | ![Sinking Funds](docs/screenshots/sinking_funds.jpg) | ![Smart Merchant Rules](docs/screenshots/smart_rules.jpg) |

## Architecture Overview

- **Pattern**: MVVM + Repository pattern with protocol-driven dependencies.
- **Persistence**: SwiftData on-device (`Decimal` / integer minor units only — never `Double`).
- **Modules**: `WalletTrack` iOS 17+ app target + pure-Swift `WalletCore` and `WalletParser` Swift Packages for fast unit & integration testing.

## Getting Started

1. Run `./scripts/bootstrap.sh` to configure git hooks and commit template.
2. Run `./scripts/lint.sh` to verify SwiftFormat and SwiftLint.
3. Run `./scripts/test.sh` to build and test `WalletCore` and `WalletParser` via SwiftPM (and `WalletTrack.xcodeproj` when Xcode 15+ is installed).

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Decisions (ADRs)](docs/DECISIONS.md)
- [Privacy](docs/PRIVACY.md)
- [SMS Parser](docs/PARSER.md)
- [Release Engineering](docs/RELEASE.md)
- [Commit Log](COMMIT_LOG.md)
