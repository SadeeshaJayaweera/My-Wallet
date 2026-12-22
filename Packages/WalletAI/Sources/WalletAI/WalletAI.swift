import Foundation

/// Epistemic classification required on every AI financial response.
public enum AIResponseKind: String, Sendable, Equatable {
    case recordedFact
    case estimate
    case hypotheticalScenario
}

/// Structured financial snapshot supplied by deterministic tools (never invented by LLM).
public struct DeterministicFinancialContext: Sendable, Equatable {
    public let currencyCode: String
    public let netWorth: Decimal
    public let monthlyIncome: Decimal
    public let monthlyExpense: Decimal
    public let totalDebt: Decimal
    public let financialHealthScore: Int?

    public init(
        currencyCode: String = "LKR",
        netWorth: Decimal,
        monthlyIncome: Decimal,
        monthlyExpense: Decimal,
        totalDebt: Decimal,
        financialHealthScore: Int? = nil
    ) {
        self.currencyCode = currencyCode
        self.netWorth = netWorth
        self.monthlyIncome = monthlyIncome
        self.monthlyExpense = monthlyExpense
        self.totalDebt = totalDebt
        self.financialHealthScore = financialHealthScore
    }
}

/// Result returned by a deterministic local AI provider or cloud-mediated provider.
public struct AIAssistantResponse: Sendable, Equatable {
    public let kind: AIResponseKind
    public let message: String
    public let toolsInvoked: [String]
    public let verifiedFigures: [Decimal]
    public let usedCloudProvider: Bool
}

/// Protocol for pluggable AI providers (on-device, deterministic fallback, or backend proxy).
public protocol AIProviderProtocol: Sendable {
    var usesCloud: Bool { get }
    func respond(to question: String, context: DeterministicFinancialContext) async throws
        -> AIAssistantResponse
}

/// Errors enforced by `AIOrchestrator` for privacy and correctness.
public enum AIOrchestratorError: Error, Equatable, Sendable {
    case cloudConsentRequired
    case unverifiedNumericClaim
}

/// Redacts sensitive identifiers before any optional cloud AI request.
public struct AIContextRedactor: Sendable {
    public init() {}

    /// Strips account-like digit sequences (>= 6 digits) and emails from user text.
    public func redact(_ text: String) -> String {
        let digitsPattern = #"\b\d{6,}\b"#
        let emailPattern = #"[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}"#
        var sanitized = text.replacingOccurrences(
            of: digitsPattern,
            with: "[REDACTED_NUMBER]",
            options: .regularExpression
        )
        sanitized = sanitized.replacingOccurrences(
            of: emailPattern,
            with: "[REDACTED_EMAIL]",
            options: [.regularExpression, .caseInsensitive]
        )
        return sanitized
    }
}

/// 100% offline deterministic assistant answering core financial questions from verified tools.
public struct DeterministicLocalAIProvider: AIProviderProtocol {
    public let usesCloud = false

    public init() {}

    public func respond(
        to question: String,
        context: DeterministicFinancialContext
    ) async throws -> AIAssistantResponse {
        let lower = question.lowercased()
        let code = context.currencyCode

        if lower.contains("net worth") {
            return AIAssistantResponse(
                kind: .recordedFact,
                message: "Your recorded net worth is \(code) \(context.netWorth).",
                toolsInvoked: ["get_net_worth"],
                verifiedFigures: [context.netWorth],
                usedCloudProvider: false
            )
        }
        if lower.contains("debt") {
            return AIAssistantResponse(
                kind: .recordedFact,
                message: "Your total recorded debt is \(code) \(context.totalDebt).",
                toolsInvoked: ["get_account_balance"],
                verifiedFigures: [context.totalDebt],
                usedCloudProvider: false
            )
        }
        if lower.contains("save") {
            let potential = context.monthlyIncome - context.monthlyExpense
            return AIAssistantResponse(
                kind: .estimate,
                message: "Based on recorded monthly cash flow, your net savings capacity is "
                    + "\(code) \(potential).",
                toolsInvoked: ["get_spending_summary", "simulate_savings"],
                verifiedFigures: [potential, context.monthlyIncome, context.monthlyExpense],
                usedCloudProvider: false
            )
        }
        if lower.contains("health") {
            let scoreText = context.financialHealthScore.map { "\($0)/100" } ?? "unavailable"
            return AIAssistantResponse(
                kind: .estimate,
                message: "Your current Financial Health Score is \(scoreText).",
                toolsInvoked: ["get_financial_health"],
                verifiedFigures: context.financialHealthScore.map { [Decimal($0)] } ?? [],
                usedCloudProvider: false
            )
        }
        return AIAssistantResponse(
            kind: .recordedFact,
            message: "This month: income \(code) \(context.monthlyIncome), "
                + "expenses \(code) \(context.monthlyExpense).",
            toolsInvoked: ["get_spending_summary"],
            verifiedFigures: [context.monthlyIncome, context.monthlyExpense],
            usedCloudProvider: false
        )
    }
}

/// Orchestrates AI providers while enforcing explicit cloud consent and redaction.
public struct AIOrchestrator: Sendable {
    private let localFallback: any AIProviderProtocol
    private let cloudProvider: (any AIProviderProtocol)?
    private let redactor: AIContextRedactor

    public init(
        localFallback: any AIProviderProtocol = DeterministicLocalAIProvider(),
        cloudProvider: (any AIProviderProtocol)? = nil,
        redactor: AIContextRedactor = AIContextRedactor()
    ) {
        self.localFallback = localFallback
        self.cloudProvider = cloudProvider
        self.redactor = redactor
    }

    /// Routes `question` to cloud AI only when explicitly consented; otherwise uses local engine.
    public func ask(
        _ question: String,
        context: DeterministicFinancialContext,
        allowCloudAI: Bool
    ) async throws -> AIAssistantResponse {
        if let cloudProvider, cloudProvider.usesCloud {
            guard allowCloudAI else {
                throw AIOrchestratorError.cloudConsentRequired
            }
            let safeQuestion = redactor.redact(question)
            return try await cloudProvider.respond(to: safeQuestion, context: context)
        }
        return try await localFallback.respond(to: question, context: context)
    }
}
