import Foundation
import Observation
import WalletCore

/// View model for the "Needs Review" inbox of low-confidence parsed messages.
@Observable
@MainActor
public final class ReviewInboxViewModel {
    public private(set) var pendingMessages: [ParsedMessageSnapshot] = []
    public private(set) var rules: [MerchantCategoryRule] = []
    public private(set) var errorMessage: String?

    private let messageRepository: ParsedMessageRepositoryProtocol
    private let ruleEngine: MerchantCategoryRuleEngine

    public init(
        messageRepository: ParsedMessageRepositoryProtocol,
        ruleEngine: MerchantCategoryRuleEngine = MerchantCategoryRuleEngine()
    ) {
        self.messageRepository = messageRepository
        self.ruleEngine = ruleEngine
    }

    /// Loads all messages with `.pendingReview` status.
    public func load() async {
        do {
            pendingMessages = try await messageRepository.fetchAll(status: .pendingReview)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Confirms a parsed message and optionally learns a merchant-to-category rule.
    public func confirm(
        _ message: ParsedMessageSnapshot,
        merchant: String? = nil,
        categoryID: UUID? = nil
    ) async {
        var updated = message
        updated.status = .confirmed
        do {
            try await messageRepository.save(updated)
            if let merchant, let categoryID {
                rules = ruleEngine.learnRule(
                    merchant: merchant,
                    categoryID: categoryID,
                    existingRules: rules
                )
            }
            pendingMessages.removeAll { $0.id == message.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Dismisses a parsed message as rejected/ignored.
    public func dismiss(_ message: ParsedMessageSnapshot) async {
        var updated = message
        updated.status = .dismissed
        do {
            try await messageRepository.save(updated)
            pendingMessages.removeAll { $0.id == message.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Bulk-confirms all currently pending messages.
    public func confirmAll() async {
        for message in pendingMessages {
            await confirm(message)
        }
    }
}
