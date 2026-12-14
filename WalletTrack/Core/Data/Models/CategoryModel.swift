import Foundation
import SwiftData
import WalletCore

/// SwiftData persistence model for a transaction category.
@Model
public final class CategoryModel {
    @Attribute(.unique) public var id: UUID
    public var name: String
    public var iconName: String
    public var colorToken: String
    public var kindRaw: String
    public var parentCategoryID: UUID?
    public var sortOrder: Int

    /// Creates a SwiftData category model.
    public init(
        id: UUID = UUID(),
        name: String,
        iconName: String,
        colorToken: String,
        kindRaw: String,
        parentCategoryID: UUID? = nil,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.colorToken = colorToken
        self.kindRaw = kindRaw
        self.parentCategoryID = parentCategoryID
        self.sortOrder = sortOrder
    }

    /// Converts this SwiftData model into a pure-Swift domain snapshot.
    public func toSnapshot() -> CategorySnapshot {
        CategorySnapshot(
            id: id,
            name: name,
            iconName: iconName,
            colorToken: colorToken,
            kind: TransactionKind(rawValue: kindRaw) ?? .expense,
            parentCategoryID: parentCategoryID,
            sortOrder: sortOrder
        )
    }

    /// Updates this model's persisted fields from a domain snapshot.
    public func update(from snapshot: CategorySnapshot) {
        name = snapshot.name
        iconName = snapshot.iconName
        colorToken = snapshot.colorToken
        kindRaw = snapshot.kind.rawValue
        parentCategoryID = snapshot.parentCategoryID
        sortOrder = snapshot.sortOrder
    }
}
