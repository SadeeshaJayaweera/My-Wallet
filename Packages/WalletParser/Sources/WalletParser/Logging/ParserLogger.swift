import os

/// Privacy-safe logger for `WalletParser` that redacts raw message bodies.
public struct ParserLogger: Sendable {
    private let logger: Logger

    /// Creates a parser logger using the WalletTrack subsystem and `parser` category.
    public init(subsystem: String = "com.sadeeshajayaweera.wallettrack") {
        logger = Logger(subsystem: subsystem, category: "parser")
    }

    /// Logs a parse outcome without including any raw message text.
    public func logOutcome(
        outcome: String,
        templateID: String?,
        confidence: Double,
        bodyLength: Int
    ) {
        let resolvedTemplate = templateID ?? "none"
        let message =
            "parse_outcome=\(outcome) template=\(resolvedTemplate) " +
            "confidence=\(confidence) length=\(bodyLength)"
        logger.info("\(message, privacy: .public)")
    }

    /// Redacts any raw message body into a safe metadata placeholder.
    public static func redact(_ rawBody: String) -> String {
        "<redacted:\(rawBody.count) chars>"
    }
}
