import OSLog

/// Logical subsystems for structured diagnostics across WalletTrack modules.
public enum LogCategory: String, CaseIterable, Sendable {
    /// Application lifecycle and navigation events.
    case app
    /// Persistence, SwiftData, and repository operations.
    case data
    /// Manual transaction creation, edits, and deletions.
    case transactions
    /// SMS/message parsing pipeline (never logs raw message bodies).
    case parser
    /// Authentication, privacy lock, and Keychain operations.
    case security
}

/// Thin Sendable wrapper around `os.Logger` that enforces category scoping
/// and replaces standard output logging across the codebase.
public struct AppLogger: Sendable {
    /// Default bundle subsystem identifier used for unified system logging.
    public static let defaultSubsystem = "com.sadeeshajayaweera.wallettrack"

    /// Subsystem recorded on every log entry.
    public let subsystem: String

    /// Category recorded on every log entry.
    public let category: LogCategory

    private let logger: Logger

    /// Creates a scoped logger for a specific module category.
    public init(
        subsystem: String = AppLogger.defaultSubsystem,
        category: LogCategory
    ) {
        self.subsystem = subsystem
        self.category = category
        logger = Logger(subsystem: subsystem, category: category.rawValue)
    }

    /// Emits a debug-level diagnostic message visible only when debugging.
    public func debug(_ message: String) {
        logger.debug("\(message, privacy: .private)")
    }

    /// Emits an informational message for normal operational milestones.
    public func info(_ message: String) {
        logger.info("\(message, privacy: .public)")
    }

    /// Emits an error-level message when an operation fails explicitly.
    public func error(_ message: String) {
        logger.error("\(message, privacy: .public)")
    }
}
