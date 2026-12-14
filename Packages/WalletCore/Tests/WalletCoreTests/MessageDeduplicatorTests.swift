import Testing
@testable import WalletCore

@Suite("MessageDeduplicator Tests")
struct MessageDeduplicatorTests {
    @Test("Uses reference ID when present and falls back to amount + time bucket")
    func dedupeKeyGeneration() {
        let deduplicator = MessageDeduplicator(timeWindowSeconds: 900)
        let refKey = deduplicator.makeDedupeKey(
            referenceID: "txn998",
            amount: 1250,
            currencyCode: "LKR",
            timestamp: .init(timeIntervalSince1970: 1_700_000_000)
        )
        #expect(refKey == "ref:TXN998")

        let amtKeyA = deduplicator.makeDedupeKey(
            referenceID: nil,
            amount: 1250,
            currencyCode: "LKR",
            timestamp: .init(timeIntervalSince1970: 1_700_000_000)
        )
        let amtKeyB = deduplicator.makeDedupeKey(
            referenceID: nil,
            amount: 1250,
            currencyCode: "LKR",
            timestamp: .init(timeIntervalSince1970: 1_700_000_060)
        )
        #expect(amtKeyA == amtKeyB)
    }

    @Test("Detects duplicate reference IDs and amount+window matches in repository")
    func detectsDuplicatesInRepository() async throws {
        let repo = InMemoryParsedMessageRepository()
        let deduplicator = MessageDeduplicator(timeWindowSeconds: 900)
        let lkr = try CurrencyCode("LKR")
        let money = Money(amount: 1250, currency: lkr)
        let now = ParsedMessageSnapshot(senderID: "COMBANK", confidence: 0.95).receivedAt

        try await repo.save(
            ParsedMessageSnapshot(
                senderID: "COMBANK",
                receivedAt: now,
                confidence: 0.95,
                status: .confirmed,
                referenceID: "ABC123",
                extractedAmount: money
            )
        )

        let dupByRef = try await deduplicator.isDuplicate(
            referenceID: "abc123",
            amount: money,
            timestamp: now.addingTimeInterval(3600),
            in: repo
        )
        let dupByAmount = try await deduplicator.isDuplicate(
            referenceID: nil,
            amount: money,
            timestamp: now.addingTimeInterval(120),
            in: repo
        )
        let isNew = try await deduplicator.isDuplicate(
            referenceID: "NEW999",
            amount: Money(amount: 500, currency: lkr),
            timestamp: now.addingTimeInterval(3600),
            in: repo
        )
        #expect(dupByRef)
        #expect(dupByAmount)
        #expect(!isNew)
    }
}
