import Foundation
import Observation
import WalletCore

/// View model for recurring rules, upcoming bills, and detected subscriptions.
@Observable
@MainActor
public final class RecurringViewModel {
    public private(set) var rules: [RecurringRuleSnapshot] = []
    public private(set) var detectedSubscriptions: [SubscriptionCandidate] = []
    public private(set) var errorMessage: String?

    private let ruleRepository: RecurringRuleRepositoryProtocol
    private let transactionRepository: TransactionRepositoryProtocol
    private let subscriptionDetector: SubscriptionDetector

    public init(
        ruleRepository: RecurringRuleRepositoryProtocol,
        transactionRepository: TransactionRepositoryProtocol,
        subscriptionDetector: SubscriptionDetector = SubscriptionDetector()
    ) {
        self.ruleRepository = ruleRepository
        self.transactionRepository = transactionRepository
        self.subscriptionDetector = subscriptionDetector
    }

    /// Loads recurring rules and detects subscription candidates from transaction history.
    public func load() async {
        do {
            rules = try await ruleRepository.fetchAll(activeOnly: false)
            let txs = try await transactionRepository.fetch(query: TransactionQuery())
            detectedSubscriptions = subscriptionDetector.detect(in: txs)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
