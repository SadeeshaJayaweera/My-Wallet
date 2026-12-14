import AppIntents
import Foundation

/// Interactive widget App Intent for one-tap expense quick-add from Home/Lock Screen.
public struct QuickAddTransactionIntent: AppIntent {
    public static let title: LocalizedStringResource = "Quick Add Expense"
    public static let description = IntentDescription(
        "Opens or logs a quick expense directly from a WalletTrack widget."
    )
    public static let openAppWhenRun = true

    @Parameter(title: "Amount")
    public var amount: Double

    @Parameter(title: "Note")
    public var note: String?

    public init() {
        amount = 0
    }

    public init(amount: Double, note: String? = nil) {
        self.amount = amount
        self.note = note
    }

    public func perform() async throws -> some IntentResult {
        .result()
    }
}
