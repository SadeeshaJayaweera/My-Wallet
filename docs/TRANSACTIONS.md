# Manual Transactions

## Overview

Phase 3 implements manual creation, editing, deletion, search, filtering, day grouping, pagination, and local receipt attachments for expenses, income, and transfers.

## Components

- **`WalletCore/Transactions`**:
  - `TransactionValidator` & `TransactionValidationError`: enforces positive `Decimal` amounts, transfer destination rules, and field length limits.
  - `AmountKeypadState`: `Decimal`-backed numeric keypad state machine.
  - `TransactionDayGroup`: groups transactions by calendar day in descending order.
  - `TransactionUndoBuffer`: holds the most recently deleted transaction for one-tap undo.
- **`WalletTrack/Features/Transactions`**:
  - `TransactionsListViewModel` & `TransactionEditorViewModel`: `@Observable @MainActor` view models.
  - `FileReceiptAttachmentStore`: persists receipt photos under Application Support with `.completeFileProtection`.
  - `AmountKeypadView`, `TransactionRowView`, `TransactionsListView`, `TransactionEditorView`.
