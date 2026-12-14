# Recurring & Subscriptions

- **RecurringRuleEngine** (`WalletCore`): evaluates due active rules and computes next due dates for daily, weekly, biweekly, monthly, and yearly frequencies.
- **SubscriptionDetector** (`WalletCore`): identifies repeated merchant+amount expense pairs as subscription candidates.
- **UI** (`RecurringViewModel`, `RecurringListView`): displays recurring rules and detected subscriptions.
