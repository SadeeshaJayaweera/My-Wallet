import Foundation
import SwiftData
import WalletCore

/// SwiftData-backed implementation of `ParsedMessageRepositoryProtocol`.
@ModelActor
public actor SwiftDataParsedMessageRepository: ParsedMessageRepositoryProtocol {
    public func fetchAll(status: ParsedMessageStatus?) async throws -> [ParsedMessageSnapshot] {
        let descriptor = FetchDescriptor<ParsedMessageModel>(
            sortBy: [SortDescriptor(\.receivedAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
            .map { $0.toSnapshot() }
            .filter { status == nil || $0.status == status }
    }

    public func fetch(id: UUID) async throws -> ParsedMessageSnapshot? {
        try fetchModel(id: id)?.toSnapshot()
    }

    public func save(_ message: ParsedMessageSnapshot) async throws {
        if let existing = try fetchModel(id: message.id) {
            existing.update(from: message)
        } else {
            let model = ParsedMessageModel(
                id: message.id,
                senderID: message.senderID,
                receivedAt: message.receivedAt,
                confidence: message.confidence,
                statusRaw: message.status.rawValue,
                linkedTransactionID: message.linkedTransactionID,
                referenceID: message.referenceID,
                extractedAmount: message.extractedAmount?.amount,
                extractedCurrencyCode: message.extractedAmount?.currency.rawValue
            )
            modelContext.insert(model)
        }
        try modelContext.save()
    }

    public func delete(id: UUID) async throws {
        guard let existing = try fetchModel(id: id) else {
            throw RepositoryError.notFound(entity: "ParsedMessage", id: id)
        }
        modelContext.delete(existing)
        try modelContext.save()
    }

    private func fetchModel(id: UUID) throws -> ParsedMessageModel? {
        let descriptor = FetchDescriptor<ParsedMessageModel>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }
}
