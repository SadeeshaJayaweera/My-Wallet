import SwiftUI

/// Fallback sheet for pasting or sharing a bank SMS message for parsing.
public struct PasteMessageSheet: View {
    @State private var messageBody = ""
    @State private var senderID = ""
    private let onSubmit: (String, String?) -> Void
    @Environment(\.dismiss) private var dismiss

    public init(onSubmit: @escaping (String, String?) -> Void) {
        self.onSubmit = onSubmit
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section("Bank Message") {
                    TextField("Sender ID (optional)", text: $senderID)
                        .textInputAutocapitalization(.characters)
                    TextEditor(text: $messageBody)
                        .frame(minHeight: 120)
                }
            }
            .navigationTitle("Paste Bank SMS")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Parse") {
                        let trimmedSender = senderID.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSubmit(messageBody, trimmedSender.isEmpty ? nil : trimmedSender)
                        dismiss()
                    }
                    .disabled(messageBody.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    PasteMessageSheet { _, _ in }
}
