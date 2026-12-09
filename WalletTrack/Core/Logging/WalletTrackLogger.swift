import WalletCore

/// App-level logger factory binding `WalletCore.AppLogger` categories
/// to the WalletTrack bundle identifier.
enum WalletTrackLogger {
    /// Logger for application lifecycle and root navigation.
    static let app = AppLogger(category: .app)

    /// Logger for SwiftData persistence and repositories.
    static let data = AppLogger(category: .data)

    /// Logger for manual and imported transaction flows.
    static let transactions = AppLogger(category: .transactions)
}
