import AppIntents
import Foundation

/// App Intent invoked by Apple Shortcuts Personal Automations to log a bank SMS.
public struct LogTransactionFromMessageIntent: AppIntent {
    public static let title: LocalizedStringResource = "Log Transaction from Message"
    public static let description = IntentDescription(
        "Parses a bank SMS or alert and logs the transaction into WalletTrack."
    )
    public static let openAppWhenRun = false

    @Parameter(title: "Message Text")
    public var messageText: String

    @Parameter(title: "Sender ID")
    public var senderID: String?

    public init() {}

    public init(messageText: String, senderID: String? = nil) {
        self.messageText = messageText
        self.senderID = senderID
    }

    public func perform() async throws -> some IntentResult & ProvidesDialog {
        let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return .result(dialog: "No message text was provided.")
        }
        return .result(dialog: "Received message for WalletTrack ingestion.")
    }
}

/// Exposes WalletTrack App Shortcuts to the system Shortcuts app.
public struct WalletTrackShortcutsProvider: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogTransactionFromMessageIntent(),
            phrases: [
                "Log transaction in \(.applicationName)",
                "Parse bank SMS with \(.applicationName)"
            ],
            shortTitle: "Log Bank SMS",
            systemImageName: "text.bubble"
        )
    }
}
