import Testing
@testable import WalletCore

@Suite("Full Application Integration Tests")
struct FullAppIntegrationTests {
    @Test("Accounts, transactions, and net worth integration")
    func accountsAndNetWorth() async throws {
        let lkr = try CurrencyCode("LKR")
        let txRepo = InMemoryTransactionRepository()
        let bank = AccountSnapshot(
            name: "Commercial Bank",
            type: .bank,
            currency: lkr,
            openingBalance: 0
        )
        let groceries = CategorySnapshot(
            name: "Groceries",
            iconName: "cart",
            colorToken: "expense",
            kind: .expense
        )

        let salaryTx = TransactionSnapshot(
            kind: .income,
            money: Money(amount: 300_000, currency: lkr),
            accountID: bank.id,
            merchant: "Employer"
        )
        let groceryTx = TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 2450, currency: lkr),
            accountID: bank.id,
            categoryID: groceries.id,
            merchant: "Keells Super"
        )
        try TransactionValidator.validate(salaryTx)
        try TransactionValidator.validate(groceryTx)
        try await txRepo.save(salaryTx)
        try await txRepo.save(groceryTx)

        let allTxs = try await txRepo.fetch(query: TransactionQuery())
        let balance = AccountBalanceCalculator.balance(for: bank, transactions: allTxs).amount
        #expect(balance == 297_550)
        #expect(NetWorthCalculator().summarize(accountBalances: [(.bank, balance)])
            .netWorth == 297_550)
    }

    @Test("Deduplication and merchant rule auto-learning integration")
    func deduplicationAndRules() async throws {
        let lkr = try CurrencyCode("LKR")
        let messageRepo = InMemoryParsedMessageRepository()
        let groceries = CategorySnapshot(
            name: "Groceries",
            iconName: "cart",
            colorToken: "expense",
            kind: .expense
        )
        let now = groceries.id

        let msg = ParsedMessageSnapshot(
            senderID: "COMBANK",
            confidence: 0.95,
            status: .confirmed,
            referenceID: "CB99123",
            extractedAmount: Money(amount: 2450, currency: lkr)
        )
        try await messageRepo.save(msg)

        let isDup = try await MessageDeduplicator().isDuplicate(
            referenceID: "cb99123",
            amount: Money(amount: 2450, currency: lkr),
            timestamp: msg.receivedAt,
            in: messageRepo
        )
        #expect(isDup)

        let ruleEngine = MerchantCategoryRuleEngine()
        let rules = ruleEngine.learnRule(
            merchant: "Keells",
            categoryID: groceries.id,
            existingRules: []
        )
        #expect(ruleEngine.matchCategoryID(for: "Keells Super", rules: rules) == groceries.id)
        _ = now
    }

    @Test("Budgets, envelopes, analytics, and backup round-trip integration")
    func budgetsAnalyticsAndBackup() throws {
        let lkr = try CurrencyCode("LKR")
        let bank = AccountSnapshot(
            name: "Commercial Bank",
            type: .bank,
            currency: lkr,
            openingBalance: 0
        )
        let groceries = CategorySnapshot(
            name: "Groceries",
            iconName: "cart",
            colorToken: "expense",
            kind: .expense
        )
        let txs = [
            TransactionSnapshot(
                kind: .income,
                money: Money(amount: 300_000, currency: lkr),
                accountID: bank.id
            ),
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 2450, currency: lkr),
                accountID: bank.id,
                categoryID: groceries.id,
                merchant: "Keells Super"
            )
        ]

        let budget = BudgetSnapshot(
            categoryID: groceries.id,
            limit: Money(amount: 5000, currency: lkr)
        )
        #expect(BudgetProgressCalculator().progress(for: budget, transactions: txs)
            .remaining == 2550)
        #expect(EnvelopeBudgetCalculator().readyToAssign(
            totalIncome: 300_000,
            assignedAmounts: [5000]
        ) == 295_000)
        #expect(AnalyticsAggregator().incomeVsExpense(from: txs).net == 297_550)

        let exporter = TransactionExporter()
        #expect(exporter.exportCSV(transactions: txs).contains("Keells Super"))
        let archive = BackupArchive(accounts: [bank], categories: [groceries], transactions: txs)
        let decoded = try exporter.decodeBackup(exporter.encodeBackup(archive))
        #expect(decoded.transactions.count == 2)
    }
}
