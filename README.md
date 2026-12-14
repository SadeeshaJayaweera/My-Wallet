# My-Wallet

**WalletTrack** is a production-grade, 100% offline-first personal expense
and wallet tracker for iOS 17+.

## Vision

Keep full ownership of your financial data on-device while automatically
capturing debit and credit alerts via Apple Shortcuts Personal Automations and
App Intents, with Share Sheet, clipboard, and fast manual entry fallbacks.

## Features

- **Automatic SMS Alert Capture**: Shortcuts Automation + App Intents parsing
  for bank debit/credit messages, plus Share Sheet and clipboard fallback.
- **Multi-Wallet Management**: Cash, bank accounts, cards, e-wallets, and
  transfers with `Decimal`-accurate balances.
- **Budgets, Goals & Analytics**: Category budgets, savings goals, recurring
  subscriptions, Swift Charts insights, and Home/Lock Screen widgets.
- **Privacy First**: Zero third-party analytics, local SwiftData storage,
  Face ID lock, and optional encrypted backup.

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
- **Persistence**: SwiftData on-device (`Decimal` / integer minor units only).
- **Modules**: `WalletTrack` iOS 17+ app target + pure-Swift `WalletCore` and
  `WalletParser` Swift Packages for fast unit testing.

## Getting Started

1. Run `./scripts/bootstrap.sh` to configure git hooks and commit template.
2. Run `./scripts/lint.sh` to verify SwiftFormat and SwiftLint.
3. Run `./scripts/test.sh` to build and test `WalletCore` via SwiftPM (and
   `WalletTrack.xcodeproj` when Xcode 15+ is installed).

## Documentation

- [Architecture](docs/ARCHITECTURE.md)
- [Decisions (ADRs)](docs/DECISIONS.md)
- [Privacy](docs/PRIVACY.md)
- [Commit Log](COMMIT_LOG.md)
