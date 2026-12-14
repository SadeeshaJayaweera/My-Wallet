import Foundation

/// Rule mapping a merchant substring to a category.
public struct MerchantCategoryRule: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public let pattern: String
    public let categoryID: UUID
    public let priority: Int
    public let isAutoLearned: Bool

    /// Creates a merchant-to-category rule.
    public init(
        id: UUID = UUID(),
        pattern: String,
        categoryID: UUID,
        priority: Int = 10,
        isAutoLearned: Bool = false
    ) {
        self.id = id
        self.pattern = pattern
        self.categoryID = categoryID
        self.priority = priority
        self.isAutoLearned = isAutoLearned
    }
}

/// Evaluates and auto-learns merchant-to-category rules.
public struct MerchantCategoryRuleEngine: Sendable {
    public init() {}

    /// Returns the highest-priority matching category ID for a merchant name.
    public func matchCategoryID(
        for merchant: String?,
        rules: [MerchantCategoryRule]
    ) -> UUID? {
        guard let merchant = merchant?.trimmingCharacters(in: .whitespacesAndNewlines),
              !merchant.isEmpty
        else {
            return nil
        }

        let sorted = rules.sorted { $0.priority > $1.priority }
        return sorted.first { rule in
            !rule.pattern.isEmpty &&
                merchant.localizedCaseInsensitiveContains(rule.pattern)
        }?.categoryID
    }

    /// Creates or updates an auto-learned rule when a user confirms a merchant's category.
    public func learnRule(
        merchant: String,
        categoryID: UUID,
        existingRules: [MerchantCategoryRule]
    ) -> [MerchantCategoryRule] {
        let normalized = merchant.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return existingRules }

        var updated = existingRules.filter {
            !($0.isAutoLearned && $0.pattern.caseInsensitiveCompare(normalized) == .orderedSame)
        }
        updated.append(
            MerchantCategoryRule(
                pattern: normalized,
                categoryID: categoryID,
                priority: 5,
                isAutoLearned: true
            )
        )
        return updated
    }
}
