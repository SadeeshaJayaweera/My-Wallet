import Testing
@testable import WalletCore

@Suite("Flagship Features Tests")
struct FlagshipFeaturesTests {
    @Test("EnvelopeBudgetCalculator computes Ready to Assign")
    func readyToAssign() {
        let calc = EnvelopeBudgetCalculator()
        #expect(calc
            .readyToAssign(totalIncome: 300_000, assignedAmounts: [100_000, 50000]) == 150_000)
    }

    @Test("SharedExpenseSplitter computes equal per-person balances")
    func equalSplit() {
        let splitter = SharedExpenseSplitter()
        let balances = splitter.equalSplit(
            total: 3000,
            paidBy: "Alice",
            participants: ["Alice", "Bob", "Carol"]
        )
        #expect(balances.first { $0.name == "Alice" }?.netOwed == 2000)
        #expect(balances.first { $0.name == "Bob" }?.netOwed == -1000)
    }
}
