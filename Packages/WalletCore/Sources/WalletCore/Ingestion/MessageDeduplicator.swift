import Foundation

/// Computes deduplication keys and checks whether an incoming parsed message is a duplicate.
public struct MessageDeduplicator: Sendable {
    private let timeWindowSeconds: TimeInterval

    /// Creates a deduplicator with a configurable time window (defaults to 15 minutes).
    public init(timeWindowSeconds: TimeInterval = 900) {
        self.timeWindowSeconds = timeWindowSeconds
    }

    /// Builds a stable deduplication key from reference ID, or amount + currency + time bucket.
    public func makeDedupeKey(
        referenceID: String?,
        amount: Decimal,
        currencyCode: String,
        timestamp: Date
    ) -> String {
        if let referenceID, !referenceID.isEmpty {
            return "ref:\(referenceID.uppercased())"
        }
        let bucket = Int(timestamp.timeIntervalSince1970 / max(1, timeWindowSeconds))
        return "amt:\(currencyCode.uppercased()):\(amount):\(bucket)"
    }

    /// Returns `true` if a matching reference ID or amount+time-window entry exists.
    public func isDuplicate(
        referenceID: String?,
        amount: Money,
        timestamp: Date,
        in repository: ParsedMessageRepositoryProtocol
    ) async throws -> Bool {
        let existing = try await repository.fetchAll(status: nil)
        return existing.contains { message in
            if let referenceID, let existingRef = message.referenceID, !referenceID.isEmpty {
                if existingRef.caseInsensitiveCompare(referenceID) == .orderedSame {
                    return true
                }
            }
            guard let existingAmount = message.extractedAmount,
                  existingAmount == amount
            else {
                return false
            }
            return abs(message.receivedAt.timeIntervalSince(timestamp)) <= timeWindowSeconds
        }
    }
}
