import Foundation
import SwiftData
import WalletCore

/// SwiftData persistence model for a parsed bank or wallet message record.
@Model
public final class ParsedMessageModel {
    @Attribute(.unique) public var id: UUID
    public var senderID: String
    public var receivedAt: Date
    public var confidence: Double
    public var statusRaw: String
    public var linkedTransactionID: UUID?
    public var referenceID: String?
    public var extractedAmount: Decimal?
    public var extractedCurrencyCode: String?

    /// Creates a SwiftData parsed message model.
    public init(
        id: UUID = UUID(),
        senderID: String,
        receivedAt: Date = Date(),
        confidence: Double,
        statusRaw: String = ParsedMessageStatus.pendingReview.rawValue,
        linkedTransactionID: UUID? = nil,
        referenceID: String? = nil,
        extractedAmount: Decimal? = nil,
        extractedCurrencyCode: String? = nil
    ) {
        self.id = id
        self.senderID = senderID
        self.receivedAt = receivedAt
        self.confidence = confidence
        self.statusRaw = statusRaw
        self.linkedTransactionID = linkedTransactionID
        self.referenceID = referenceID
        self.extractedAmount = extractedAmount
        self.extractedCurrencyCode = extractedCurrencyCode
    }

    /// Converts this SwiftData model into a pure-Swift domain snapshot.
    public func toSnapshot() -> ParsedMessageSnapshot {
        let status = ParsedMessageStatus(rawValue: statusRaw) ?? .pendingReview
        let extractedMoney: Money? = if let amount = extractedAmount {
            Money(
                amount: amount,
                currency: extractedCurrencyCode.flatMap { try? CurrencyCode($0) } ?? .lkr
            )
        } else {
            nil
        }

        return ParsedMessageSnapshot(
            id: id,
            senderID: senderID,
            receivedAt: receivedAt,
            confidence: confidence,
            status: status,
            linkedTransactionID: linkedTransactionID,
            referenceID: referenceID,
            extractedAmount: extractedMoney
        )
    }

    /// Updates this model's persisted fields from a domain snapshot.
    public func update(from snapshot: ParsedMessageSnapshot) {
        senderID = snapshot.senderID
        receivedAt = snapshot.receivedAt
        confidence = snapshot.confidence
        statusRaw = snapshot.status.rawValue
        linkedTransactionID = snapshot.linkedTransactionID
        referenceID = snapshot.referenceID
        extractedAmount = snapshot.extractedAmount?.amount
        extractedCurrencyCode = snapshot.extractedAmount?.currency.rawValue
    }
}
