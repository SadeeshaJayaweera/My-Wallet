import SwiftUI
import WalletCore

/// Inbox for reviewing low-confidence parsed SMS messages.
public struct ReviewInboxView: View {
    @State private var viewModel: ReviewInboxViewModel

    public init(viewModel: ReviewInboxViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        List {
            if viewModel.pendingMessages.isEmpty {
                WTEmptyState(
                    systemImage: "tray",
                    title: "All Caught Up",
                    message: "No parsed messages need review right now."
                )
            } else {
                ForEach(viewModel.pendingMessages) { message in
                    HStack {
                        VStack(alignment: .leading, spacing: SpacingTokens.xxs) {
                            Text(message.senderID)
                                .font(TypographyTokens.headline)
                            Text("Confidence: \(Int(message.confidence * 100))%")
                                .font(TypographyTokens.caption)
                                .foregroundStyle(ColorTokens.textSecondary)
                        }
                        Spacer()
                        Button("Confirm") {
                            Task { await viewModel.confirm(message) }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .swipeActions(edge: .trailing) {
                        Button("Dismiss", role: .destructive) {
                            Task { await viewModel.dismiss(message) }
                        }
                    }
                }
            }
        }
        .navigationTitle("Needs Review")
        .toolbar {
            if !viewModel.pendingMessages.isEmpty {
                ToolbarItem(placement: .primaryAction) {
                    Button("Confirm All") {
                        Task { await viewModel.confirmAll() }
                    }
                }
            }
        }
        .task { await viewModel.load() }
    }
}
