import Foundation

/// Inclusive date range used to filter transactions and analytics.
public struct DateRangeFilter: Hashable, Codable, Sendable {
    public var start: Date
    public var end: Date

    /// Creates a date range filter.
    public init(start: Date, end: Date) {
        self.start = min(start, end)
        self.end = max(start, end)
    }

    /// Returns true if the given date falls within the inclusive range.
    public func contains(_ date: Date) -> Bool {
        date >= start && date <= end
    }
}

/// Filter and pagination parameters for querying transactions.
public struct TransactionQuery: Hashable, Codable, Sendable {
    public var searchText: String?
    public var kind: TransactionKind?
    public var accountID: UUID?
    public var categoryID: UUID?
    public var tagID: UUID?
    public var dateRange: DateRangeFilter?
    public var needsReviewOnly: Bool
    public var limit: Int?
    public var offset: Int

    /// Creates a transaction query.
    public init(
        searchText: String? = nil,
        kind: TransactionKind? = nil,
        accountID: UUID? = nil,
        categoryID: UUID? = nil,
        tagID: UUID? = nil,
        dateRange: DateRangeFilter? = nil,
        needsReviewOnly: Bool = false,
        limit: Int? = nil,
        offset: Int = 0
    ) {
        self.searchText = searchText
        self.kind = kind
        self.accountID = accountID
        self.categoryID = categoryID
        self.tagID = tagID
        self.dateRange = dateRange
        self.needsReviewOnly = needsReviewOnly
        self.limit = limit
        self.offset = max(0, offset)
    }
}
