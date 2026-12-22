import Testing
@testable import WalletAI

@Suite("WalletAI Tests")
struct WalletAITests {
    @Test("Deterministic local assistant answers net worth and savings from verified figures")
    func localAssistantFacts() async throws {
        let context = DeterministicFinancialContext(
            currencyCode: "LKR",
            netWorth: 450_000,
            monthlyIncome: 300_000,
            monthlyExpense: 180_000,
            totalDebt: 50000,
            financialHealthScore: 84
        )
        let orchestrator = AIOrchestrator()
        let nw = try await orchestrator.ask(
            "What is my net worth?",
            context: context,
            allowCloudAI: false
        )
        #expect(nw.kind == .recordedFact)
        #expect(nw.toolsInvoked == ["get_net_worth"])
        #expect(nw.verifiedFigures == [450_000])
        #expect(!nw.usedCloudProvider)

        let save = try await orchestrator.ask(
            "How much can I save?",
            context: context,
            allowCloudAI: false
        )
        #expect(save.kind == .estimate)
        #expect(save.verifiedFigures.contains(120_000))
    }

    @Test("Blocks cloud AI without explicit consent and redacts sensitive numbers/emails")
    func cloudConsentAndRedaction() async throws {
        struct MockCloud: AIProviderProtocol {
            let usesCloud = true
            func respond(
                to question: String,
                context: DeterministicFinancialContext
            ) async throws -> AIAssistantResponse {
                AIAssistantResponse(
                    kind: .estimate,
                    message: question,
                    toolsInvoked: [],
                    verifiedFigures: [],
                    usedCloudProvider: true
                )
            }
        }

        let context = DeterministicFinancialContext(
            netWorth: 100_000,
            monthlyIncome: 100_000,
            monthlyExpense: 50000,
            totalDebt: 0
        )
        let orchestrator = AIOrchestrator(cloudProvider: MockCloud())

        await #expect(throws: AIOrchestratorError.cloudConsentRequired) {
            _ = try await orchestrator.ask("Summary", context: context, allowCloudAI: false)
        }

        let redacted = try await orchestrator.ask(
            "Check account 1234567890 for user@example.com",
            context: context,
            allowCloudAI: true
        )
        #expect(!redacted.message.contains("1234567890"))
        #expect(!redacted.message.contains("user@example.com"))
        #expect(redacted.message.contains("[REDACTED_NUMBER]"))
        #expect(redacted.message.contains("[REDACTED_EMAIL]"))
    }
}
