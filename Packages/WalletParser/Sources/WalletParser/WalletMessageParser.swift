import Foundation

/// Top-level SMS message parser composing normalization, classification, extraction, and scoring.
public struct WalletMessageParser: MessageParser {
    private let normalizer: MessageNormalizer
    private let classifier: MessageClassifier
    private let registry: TemplateRegistry
    private let amountExtractor: AmountExtractor
    private let directionDetector: DirectionDetector
    private let accountHintExtractor: AccountHintExtractor
    private let balanceExtractor: BalanceExtractor
    private let merchantExtractor: MerchantExtractor
    private let referenceExtractor: ReferenceExtractor
    private let dateExtractor: DateExtractor
    private let scorer: ConfidenceScorer
    private let logger: ParserLogger

    /// Creates a `WalletMessageParser` with default or injected components.
    public init(
        normalizer: MessageNormalizer = MessageNormalizer(),
        classifier: MessageClassifier = MessageClassifier(),
        registry: TemplateRegistry = TemplateRegistry(),
        amountExtractor: AmountExtractor = AmountExtractor(),
        directionDetector: DirectionDetector = DirectionDetector(),
        accountHintExtractor: AccountHintExtractor = AccountHintExtractor(),
        balanceExtractor: BalanceExtractor = BalanceExtractor(),
        merchantExtractor: MerchantExtractor = MerchantExtractor(),
        referenceExtractor: ReferenceExtractor = ReferenceExtractor(),
        dateExtractor: DateExtractor = DateExtractor(),
        scorer: ConfidenceScorer = ConfidenceScorer(),
        logger: ParserLogger = ParserLogger()
    ) {
        self.normalizer = normalizer
        self.classifier = classifier
        self.registry = registry
        self.amountExtractor = amountExtractor
        self.directionDetector = directionDetector
        self.accountHintExtractor = accountHintExtractor
        self.balanceExtractor = balanceExtractor
        self.merchantExtractor = merchantExtractor
        self.referenceExtractor = referenceExtractor
        self.dateExtractor = dateExtractor
        self.scorer = scorer
        self.logger = logger
    }

    /// Parses an incoming message into a transaction, rejection, or unrecognized outcome.
    public func parse(_ input: MessageInput) -> ParseOutcome {
        let normalized = normalizer.normalize(input.body)

        switch classifier.classify(lowercasedBody: normalized.lowercased) {
        case let .rejected(reason):
            logger.logOutcome(
                outcome: "rejected_\(reason.rawValue)",
                templateID: nil,
                confidence: 0,
                bodyLength: input.body.count
            )
            return .rejected(reason)
        case .transactionCandidate:
            break
        }

        let template = registry.matchTemplate(sender: input.sender)
        guard let amount = amountExtractor.extractPrimaryAmount(from: normalized.text) else {
            logger.logOutcome(
                outcome: "unrecognized",
                templateID: template?.id,
                confidence: 0,
                bodyLength: input.body.count
            )
            return .unrecognized
        }

        let transaction = buildTransaction(
            normalized: normalized,
            amount: amount,
            templateID: template?.id,
            receivedAt: input.receivedAt
        )

        logger.logOutcome(
            outcome: "transaction",
            templateID: template?.id,
            confidence: transaction.confidence,
            bodyLength: input.body.count
        )
        return .transaction(transaction)
    }

    private func buildTransaction(
        normalized: MessageNormalizer.Output,
        amount: ParsedField<ParserMoney>,
        templateID: String?,
        receivedAt: Date
    ) -> ParsedTransaction {
        let direction = directionDetector.detect(lowercasedBody: normalized.lowercased)
        let accountLast4 = accountHintExtractor.extractLast4(from: normalized.text)
        let balance = balanceExtractor.extractBalance(from: normalized.text)
        let merchant = merchantExtractor.extractMerchant(from: normalized.text)
        let referenceID = referenceExtractor.extractReferenceID(from: normalized.text)
        let timestamp = dateExtractor.extractDate(from: normalized.text, fallback: receivedAt)

        let confidence = scorer.score(
            ConfidenceScorer.Signals(
                hasAmount: true,
                direction: direction,
                hasMerchant: merchant != nil,
                hasAccountLast4: accountLast4 != nil,
                hasReferenceID: referenceID != nil,
                matchedTemplate: templateID != nil
            )
        )

        return ParsedTransaction(
            amount: amount,
            direction: direction,
            balance: balance,
            accountLast4: accountLast4,
            merchant: merchant,
            referenceID: referenceID,
            timestamp: timestamp,
            templateID: templateID,
            confidence: confidence
        )
    }
}
