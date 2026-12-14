import Foundation

/// Review status of an ingested bank or wallet message.
public enum ParsedMessageStatus: String, Codable, CaseIterable, Sendable {
    case pendingReview
    case confirmed
    case rejected
}

/// Value-type snapshot of a parsed SMS or share-sheet message record.
public struct ParsedMessageSnapshot: Identifiable, Hashable, Codable, Sendable {
    public let id: UUID
    public var senderID: String
    public var receivedAt: Date
    public var confidence: Double
    public var status: ParsedMessageStatus
    public var linkedTransactionID: UUID?
    public var referenceID: String?
    public var extractedAmount: Money?

    /// Creates a parsed message snapshot.
    public init(
        id: UUID = UUID(),
        senderID: String,
        receivedAt: Date = Date(),
        confidence: Double,
        status: ParsedMessageStatus = .pendingReview,
        linkedTransactionID: UUID? = nil,
        referenceID: String? = nil,
        extractedAmount: Money? = nil
    ) {
        self.id = id
        self.senderID = senderID
        self.receivedAt = receivedAt
        self.confidence = confidence
        self.status = status
        self.linkedTransactionID = linkedTransactionID
        self.referenceID = referenceID
        self.extractedAmount = extractedAmount
    }
}
