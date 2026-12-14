import Foundation

/// Validation errors for creating or editing a manual transaction.
public enum TransactionValidationError: Error, Equatable, LocalizedError, Sendable {
    case nonPositiveAmount
    case missingDestinationAccount
    case sameSourceAndDestinationAccount
    case merchantTooLong(maxLength: Int)
    case noteTooLong(maxLength: Int)

    public var errorDescription: String? {
        switch self {
        case .nonPositiveAmount:
            "Amount must be greater than zero."
        case .missingDestinationAccount:
            "Transfers require a destination account."
        case .sameSourceAndDestinationAccount:
            "Source and destination accounts must be different."
        case let .merchantTooLong(maxLength):
            "Merchant name cannot exceed \(maxLength) characters."
        case let .noteTooLong(maxLength):
            "Note cannot exceed \(maxLength) characters."
        }
    }
}

/// Validates manual transaction inputs before persistence.
public enum TransactionValidator {
    public static let maxMerchantLength = 80
    public static let maxNoteLength = 500

    /// Validates a transaction snapshot, throwing `TransactionValidationError` on failure.
    public static func validate(_ transaction: TransactionSnapshot) throws {
        if transaction.money.amount <= 0 {
            throw TransactionValidationError.nonPositiveAmount
        }
        if transaction.kind == .transfer {
            guard let destination = transaction.destinationAccountID else {
                throw TransactionValidationError.missingDestinationAccount
            }
            if destination == transaction.accountID {
                throw TransactionValidationError.sameSourceAndDestinationAccount
            }
        }
        if transaction.merchant.count > maxMerchantLength {
            throw TransactionValidationError.merchantTooLong(maxLength: maxMerchantLength)
        }
        if transaction.note.count > maxNoteLength {
            throw TransactionValidationError.noteTooLong(maxLength: maxNoteLength)
        }
    }
}
