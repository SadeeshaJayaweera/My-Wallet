import Foundation
import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("ReviewInboxViewModel Tests")
struct ReviewInboxViewModelTests {
    @Test("Loads pending messages, confirms, and auto-learns merchant rules")
    @MainActor
    func confirmAndLearn() async throws {
        let repo = InMemoryParsedMessageRepository()
        let msg = ParsedMessageSnapshot(
            senderID: "COMBANK",
            confidence: 0.65,
            status: .pendingReview
        )
        try await repo.save(msg)

        let viewModel = ReviewInboxViewModel(messageRepository: repo)
        await viewModel.load()
        #expect(viewModel.pendingMessages.count == 1)

        let categoryID = UUID()
        await viewModel.confirm(msg, merchant: "Keells Super", categoryID: categoryID)
        #expect(viewModel.pendingMessages.isEmpty)
        #expect(viewModel.rules.count == 1)
    }
}
