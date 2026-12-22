import AppIntents
import Foundation

/// Interactive widget App Intent for one-tap expense quick-add from Home/Lock Screen.
///
/// Accepts `amountText` rather than `Double` so monetary values are always parsed as `Decimal`.
public struct QuickAddTransactionIntent: AppIntent {
    public static let title: LocalizedStringResource = "Quick Add Expense"
    public static let description = IntentDescription(
        "Opens or logs a quick expense directly from a WalletTrack widget."
    )
    public static let openAppWhenRun = true

    @Parameter(title: "Amount")
    public var amountText: String

    @Parameter(title: "Note")
    public var note: String?

    public init() {
        amountText = "0"
    }

    public init(amount: Decimal, note: String? = nil) {
        amountText = "\(amount)"
        self.note = note
    }

    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let cleaned = amountText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: "")
        guard let decimalAmount = Decimal(string: cleaned), decimalAmount > 0 else {
            return .result(dialog: "Please enter a valid positive amount.")
        }
        let amountString = "\(decimalAmount)"
        return .result(dialog: "Opened WalletTrack to log \(amountString).")
    }
}
