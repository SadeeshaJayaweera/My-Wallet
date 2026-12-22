import Testing
@testable import WalletParser

@Suite("ConfidenceScorer Tests")
struct ConfidenceScorerTests {
    @Test("Default threshold matches 0.80 and flags lower scores for review")
    func defaultThreshold() {
        let scorer = ConfidenceScorer()
        #expect(scorer.threshold == 0.80)
        #expect(scorer.requiresReview(score: 0.79))
        #expect(!scorer.requiresReview(score: 0.80))
    }

    @Test("Clamps out-of-range thresholds into allowed bounds")
    func thresholdBounds() {
        let tooLow = ConfidenceScorer(threshold: 0.10)
        #expect(tooLow.threshold == ConfidenceScorer.allowedThresholdRange.lowerBound)

        let tooHigh = ConfidenceScorer(threshold: 1.50)
        #expect(tooHigh.threshold == ConfidenceScorer.allowedThresholdRange.upperBound)

        let custom = ConfidenceScorer(threshold: 0.90)
        #expect(custom.threshold == 0.90)
        #expect(custom.requiresReview(score: 0.85))
        #expect(!custom.requiresReview(score: 0.90))
    }
}
