import Foundation
import SwiftData
import WalletCore

/// SwiftData persistence model for a user-defined tag.
@Model
public final class TagModel {
    @Attribute(.unique) public var id: UUID
    public var name: String
    public var colorToken: String

    /// Creates a SwiftData tag model.
    public init(
        id: UUID = UUID(),
        name: String,
        colorToken: String = "accent"
    ) {
        self.id = id
        self.name = name
        self.colorToken = colorToken
    }

    /// Converts this SwiftData model into a pure-Swift domain snapshot.
    public func toSnapshot() -> TagSnapshot {
        TagSnapshot(id: id, name: name, colorToken: colorToken)
    }

    /// Updates this model's persisted fields from a domain snapshot.
    public func update(from snapshot: TagSnapshot) {
        name = snapshot.name
        colorToken = snapshot.colorToken
    }
}
