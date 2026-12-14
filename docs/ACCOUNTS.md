# Wallets & Accounts

## Overview

Phase 4 implements multi-wallet/account management, balance calculation, net worth aggregation, archiving, reordering, and balance reconciliation.

## Components

- **`WalletCore/Accounts`**:
  - `AccountBalanceCalculator`: computes per-account balance from opening balance, income, expenses, and incoming/outgoing transfers, plus net worth across active accounts.
  - `AccountReconciler`: generates an income/expense adjustment `TransactionSnapshot` when reconciling to a target balance.
- **`WalletTrack/Features/Accounts`**:
  - `AccountsViewModel`: `@Observable @MainActor` view model for loading balances, net worth, archiving, reordering, and reconciliation.
  - `AccountsListView`: displays net worth, account balances, and archive swipe actions.
