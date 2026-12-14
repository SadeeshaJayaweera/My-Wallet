import Foundation

/// Recurrence period for a spending budget.
public enum BudgetPeriod: String, Codable, CaseIterable, Sendable {
    case weekly
    case monthly
    case yearly
}

/// Value-type snapshot of a category budget.
public struct BudgetSnapshot: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var categoryID: UUID
    public var limit: Money
    public var period: BudgetPeriod
    public var rolloverEnabled: Bool
    public var startDate: Date

    /// Creates a budget snapshot.
    public init(
        id: UUID = UUID(),
        categoryID: UUID,
        limit: Money,
        period: BudgetPeriod = .monthly,
        rolloverEnabled: Bool = false,
        startDate: Date = Date()
    ) {
        self.id = id
        self.categoryID = categoryID
        self.limit = limit
        self.period = period
        self.rolloverEnabled = rolloverEnabled
        self.startDate = startDate
    }
}

/// Value-type snapshot of a savings goal.
public struct GoalSnapshot: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var targetAmount: Money
    public var savedAmount: Money
    public var targetDate: Date?
    public var iconName: String
    public var colorToken: String

    /// Creates a savings goal snapshot.
    public init(
        id: UUID = UUID(),
        name: String,
        targetAmount: Money,
        savedAmount: Money,
        targetDate: Date? = nil,
        iconName: String = "target",
        colorToken: String = "accent"
    ) {
        self.id = id
        self.name = name
        self.targetAmount = targetAmount
        self.savedAmount = savedAmount
        self.targetDate = targetDate
        self.iconName = iconName
        self.colorToken = colorToken
    }
}
