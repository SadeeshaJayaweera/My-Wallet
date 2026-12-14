import Testing
@testable import WalletCore

@Suite("MerchantCategoryRuleEngine Tests")
struct MerchantCategoryRuleEngineTests {
    @Test("Matches highest priority rule case-insensitively")
    func matchesPriorityRule() {
        let engine = MerchantCategoryRuleEngine()
        let groceriesID = CategorySnapshot(
            name: "Groceries",
            iconName: "cart",
            colorToken: "expense",
            kind: .expense
        ).id
        let diningID = CategorySnapshot(
            name: "Dining",
            iconName: "fork.knife",
            colorToken: "expense",
            kind: .expense
        ).id

        let rules = [
            MerchantCategoryRule(pattern: "keells", categoryID: diningID, priority: 1),
            MerchantCategoryRule(pattern: "keells", categoryID: groceriesID, priority: 20)
        ]

        let matched = engine.matchCategoryID(for: "Keells Super", rules: rules)
        #expect(matched == groceriesID)
        #expect(engine.matchCategoryID(for: "Unknown", rules: rules) == nil)
    }

    @Test("Auto-learns and updates merchant-to-category mapping")
    func autoLearnsRule() {
        let engine = MerchantCategoryRuleEngine()
        let coffeeID = CategorySnapshot(
            name: "Coffee",
            iconName: "cup.and.saucer",
            colorToken: "expense",
            kind: .expense
        ).id
        let rules = engine.learnRule(
            merchant: "Cafe Mocha",
            categoryID: coffeeID,
            existingRules: []
        )
        #expect(rules.count == 1)
        #expect(engine.matchCategoryID(for: "CAFE MOCHA", rules: rules) == coffeeID)
    }
}
