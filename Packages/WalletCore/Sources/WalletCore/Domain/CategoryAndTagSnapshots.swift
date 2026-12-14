import Foundation

/// Value-type snapshot of a transaction category for domain and UI use.
public struct CategorySnapshot: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var iconName: String
    public var colorToken: String
    public var kind: TransactionKind
    public var parentCategoryID: UUID?
    public var sortOrder: Int

    /// Creates a category snapshot.
    public init(
        id: UUID = UUID(),
        name: String,
        iconName: String,
        colorToken: String,
        kind: TransactionKind,
        parentCategoryID: UUID? = nil,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.colorToken = colorToken
        self.kind = kind
        self.parentCategoryID = parentCategoryID
        self.sortOrder = sortOrder
    }
}

/// Value-type snapshot of a user-defined tag.
public struct TagSnapshot: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var name: String
    public var colorToken: String

    /// Creates a tag snapshot.
    public init(
        id: UUID = UUID(),
        name: String,
        colorToken: String = "accent"
    ) {
        self.id = id
        self.name = name
        self.colorToken = colorToken
    }
}
