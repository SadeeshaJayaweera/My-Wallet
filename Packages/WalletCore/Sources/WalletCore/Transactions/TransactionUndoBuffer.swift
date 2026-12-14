import Foundation

/// Holds the most recently deleted transaction so the user can undo deletion.
public struct TransactionUndoBuffer: Equatable, Sendable {
    public private(set) var lastDeleted: TransactionSnapshot?

    /// Creates an empty undo buffer.
    public init(lastDeleted: TransactionSnapshot? = nil) {
        self.lastDeleted = lastDeleted
    }

    /// Records a deleted transaction, replacing any previous undo candidate.
    public mutating func recordDeletion(_ transaction: TransactionSnapshot) {
        lastDeleted = transaction
    }

    /// Consumes and returns the last deleted transaction, clearing the buffer.
    public mutating func popUndo() -> TransactionSnapshot? {
        defer { lastDeleted = nil }
        return lastDeleted
    }

    /// Clears any pending undo candidate.
    public mutating func clear() {
        lastDeleted = nil
    }
}
