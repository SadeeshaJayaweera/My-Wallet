import SwiftUI

/// Export & Backup management page for CSV, JSON BackupArchive, and offline storage.
public struct ExportAndBackupView: View {
    @State private var lastExportMessage: String?

    public init() {}

    public var body: some View {
        Form {
            Section("Export Data") {
                Button("Export Transactions (CSV)") {
                    lastExportMessage = "CSV export ready."
                }
                Button("Create Offline Backup (JSON)") {
                    lastExportMessage = "BackupArchive JSON ready."
                }
            }

            if let lastExportMessage {
                Section("Status") {
                    Text(lastExportMessage)
                        .foregroundStyle(ColorTokens.income)
                }
            }

            Section("Privacy") {
                Label("All exports stay on-device until shared.", systemImage: "lock.shield")
                    .foregroundStyle(ColorTokens.textSecondary)
            }
        }
        .navigationTitle("Export & Backup")
    }
}

#Preview {
    NavigationStack {
        ExportAndBackupView()
    }
}
