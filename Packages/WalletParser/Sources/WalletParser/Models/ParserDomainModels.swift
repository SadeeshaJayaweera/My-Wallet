import Foundation

/// Direction of a parsed financial transaction.
public enum TransactionDirection: String, Codable, Sendable, Equatable {
    case debit
    case credit
    case unknown
}

/// ISO 4217 3-letter currency code.
public struct ParserCurrencyCode: Hashable, Codable, Sendable {
    /// Uppercase 3-letter ISO 4217 code.
    public let rawValue: String

    /// Creates a validated ISO 4217 currency code.
    public init(_ code: String) throws {
        let normalized = code.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard normalized.count == 3, normalized.allSatisfy(\.isASCII),
              normalized.allSatisfy(\.isLetter)
        else {
            throw ParserError.invalidCurrencyCode(code)
        }
        rawValue = normalized
    }
}

/// Exact monetary value backed by `Decimal` (never `Double`).
public struct ParserMoney: Hashable, Codable, Sendable {
    /// Exact decimal amount.
    public let amount: Decimal
    /// Currency code.
    public let currency: ParserCurrencyCode

    /// Creates a monetary value.
    public init(amount: Decimal, currency: ParserCurrencyCode) {
        self.amount = amount
        self.currency = currency
    }
}

/// A parsed field paired with its optional UTF-16 offset range in the source message.
public struct ParsedField<Value: Codable & Sendable & Equatable>: Codable, Sendable, Equatable {
    /// Extracted value.
    public let value: Value
    /// UTF-16 start offset in the normalized text, if available.
    public let location: Int?
    /// UTF-16 length in the normalized text, if available.
    public let length: Int?

    /// Creates a parsed field.
    public init(value: Value, location: Int? = nil, length: Int? = nil) {
        self.value = value
        self.location = location
        self.length = length
    }
}

/// Reason a message was rejected as non-transactional.
public enum RejectionReason: String, Codable, Sendable, Equatable {
    case otp
    case promo
    case info
    case failed
    case other
}

/// Structured transaction extracted from a bank SMS.
public struct ParsedTransaction: Codable, Sendable, Equatable {
    /// Transaction amount and currency.
    public let amount: ParsedField<ParserMoney>
    /// Debit, credit, or unknown direction.
    public let direction: TransactionDirection
    /// Optional available or ledger balance after transaction.
    public let balance: ParsedField<ParserMoney>?
    /// Optional last 4 digits of the account or card.
    public let accountLast4: String?
    /// Optional cleaned merchant or counterparty name.
    public let merchant: String?
    /// Optional bank reference / RRN / UTR / approval code.
    public let referenceID: String?
    /// Optional transaction date/time.
    public let timestamp: Date?
    /// Optional fee or charge amount.
    public let fee: ParserMoney?
    /// Template ID that matched, if any.
    public let templateID: String?
    /// Confidence score in `0.0...1.0`.
    public let confidence: Double

    /// Creates a parsed transaction result.
    public init(
        amount: ParsedField<ParserMoney>,
        direction: TransactionDirection,
        balance: ParsedField<ParserMoney>? = nil,
        accountLast4: String? = nil,
        merchant: String? = nil,
        referenceID: String? = nil,
        timestamp: Date? = nil,
        fee: ParserMoney? = nil,
        templateID: String? = nil,
        confidence: Double
    ) {
        self.amount = amount
        self.direction = direction
        self.balance = balance
        self.accountLast4 = accountLast4
        self.merchant = merchant
        self.referenceID = referenceID
        self.timestamp = timestamp
        self.fee = fee
        self.templateID = templateID
        self.confidence = confidence
    }
}

/// Outcome of parsing an incoming message.
public enum ParseOutcome: Codable, Sendable, Equatable {
    case transaction(ParsedTransaction)
    case rejected(RejectionReason)
    case unrecognized
}

/// Errors thrown by `WalletParser` components.
public enum ParserError: Error, LocalizedError, Equatable, Sendable {
    case invalidCurrencyCode(String)
    case invalidTemplateSchema(String)
    case emptyInput

    public var errorDescription: String? {
        switch self {
        case let .invalidCurrencyCode(code):
            "Invalid ISO 4217 currency code: \(code)"
        case let .invalidTemplateSchema(reason):
            "Invalid bank template schema: \(reason)"
        case .emptyInput:
            "Message input body is empty."
        }
    }
}

/// Raw message input passed to `MessageParser`.
public struct MessageInput: Codable, Sendable, Equatable {
    /// Raw SMS body text.
    public let body: String
    /// Sender ID or phone number, if available.
    public let sender: String?
    /// Timestamp when the message was received.
    public let receivedAt: Date

    /// Creates a message input.
    public init(body: String, sender: String? = nil, receivedAt: Date = Date()) {
        self.body = body
        self.sender = sender
        self.receivedAt = receivedAt
    }
}

/// Protocol for parsing bank SMS messages into `ParseOutcome`.
public protocol MessageParser: Sendable {
    /// Parses a message input into a transaction, rejection, or unrecognized outcome.
    func parse(_ input: MessageInput) -> ParseOutcome
}
