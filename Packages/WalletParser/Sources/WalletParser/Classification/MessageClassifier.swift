import Foundation

/// Classifies normalized SMS messages to filter out OTPs, promos, failed attempts, and info
/// notices.
public struct MessageClassifier: Sendable {
    /// Classification result before field extraction.
    public enum Classification: Sendable, Equatable {
        case transactionCandidate
        case rejected(RejectionReason)
    }

    private let otpKeywords = [
        "otp", "one time password", "one-time password", "verification code",
        "security code", "do not share", "never share", "passcode", "auth code"
    ]

    private let failedKeywords = [
        "declined", "failed", "unsuccessful", "insufficient funds",
        "could not be processed", "transaction rejected", "invalid pin"
    ]

    private let promoKeywords = [
        "offer", "cashback", "discount", "apply now", "% off",
        "special deal", "win ", "rewards", "promo", "exclusive"
    ]

    private let infoKeywords = [
        "logged in", "login alert", "password changed", "pin changed",
        "card activated", "payment reminder", "due date", "minimum due",
        "e-statement", "statement is ready", "balance inquiry", "avl bal is"
    ]

    private let transactionSignals = [
        "debited", "credited", "spent", "withdrawn", "purchase",
        "paid", "received", "deposited", "sent", "transfer"
    ]

    public init() {}

    /// Classifies a normalized lowercased message body.
    public func classify(lowercasedBody: String) -> Classification {
        let trimmed = lowercasedBody.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return .rejected(.other)
        }

        if containsAny(otpKeywords, in: trimmed) {
            return .rejected(.otp)
        }

        if containsAny(failedKeywords, in: trimmed) {
            return .rejected(.failed)
        }

        let hasTransactionSignal = containsAny(transactionSignals, in: trimmed)

        if !hasTransactionSignal, containsAny(promoKeywords, in: trimmed) {
            return .rejected(.promo)
        }

        if !hasTransactionSignal, containsAny(infoKeywords, in: trimmed) {
            return .rejected(.info)
        }

        return .transactionCandidate
    }

    private func containsAny(_ keywords: [String], in text: String) -> Bool {
        keywords.contains { text.contains($0) }
    }
}
