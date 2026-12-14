import Foundation
import Observation
import WalletCore

/// View model for creating or editing a manual transaction.
@Observable
@MainActor
public final class TransactionEditorViewModel {
    public var kind: TransactionKind
    public var keypad: AmountKeypadState
    public var currency: CurrencyCode
    public var accountID: UUID?
    public var destinationAccountID: UUID?
    public var categoryID: UUID?
    public var selectedTagIDs: Set<UUID>
    public var merchant: String
    public var note: String
    public var occurredAt: Date
    public var validationError: String?
    public var isSaving = false

    private let existingID: UUID?
    private let existingCreatedAt: Date?
    private let transactionRepository: any TransactionRepositoryProtocol

    /// Creates an editor view model for a new or existing transaction.
    public init(
        existing: TransactionSnapshot? = nil,
        defaultCurrency: CurrencyCode = .lkr,
        defaultAccountID: UUID? = nil,
        transactionRepository: any TransactionRepositoryProtocol
    ) {
        self.transactionRepository = transactionRepository
        existingID = existing?.id
        existingCreatedAt = existing?.createdAt
        kind = existing?.kind ?? .expense
        currency = existing?.money.currency ?? defaultCurrency
        keypad = AmountKeypadState(initialAmount: existing?.money.amount)
        accountID = existing?.accountID ?? defaultAccountID
        destinationAccountID = existing?.destinationAccountID
        categoryID = existing?.categoryID
        selectedTagIDs = Set(existing?.tagIDs ?? [])
        merchant = existing?.merchant ?? ""
        note = existing?.note ?? ""
        occurredAt = existing?.occurredAt ?? Date()
    }

    /// Validates and saves the transaction, returning `true` on success.
    public func save() async -> Bool {
        validationError = nil
        guard let accountID else {
            validationError = "Please select an account."
            return false
        }

        let snapshot = TransactionSnapshot(
            id: existingID ?? UUID(),
            kind: kind,
            money: Money(amount: keypad.decimalValue, currency: currency),
            accountID: accountID,
            destinationAccountID: kind == .transfer ? destinationAccountID : nil,
            categoryID: kind == .transfer ? nil : categoryID,
            tagIDs: Array(selectedTagIDs),
            merchant: merchant.trimmingCharacters(in: .whitespacesAndNewlines),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
            occurredAt: occurredAt,
            createdAt: existingCreatedAt ?? Date()
        )

        do {
            try TransactionValidator.validate(snapshot)
            isSaving = true
            try await transactionRepository.save(snapshot)
            isSaving = false
            return true
        } catch {
            isSaving = false
            validationError = error.localizedDescription
            return false
        }
    }
}
