import Foundation

/// Commercial subscription tier for WalletTrack 2.0.
public enum SubscriptionTier: String, Codable, Sendable, Equatable {
    case free
    case pro
}

/// Feature gates distinguishing Free vs Pro capabilities.
///
/// Users **never** lose read/export access to their existing financial records when
/// a Pro subscription expires.
public enum CommercialFeature: String, CaseIterable, Sendable {
    case coreTransactions
    case accounts
    case basicBudgets
    case csvExport
    case advancedAnalytics
    case forecasting
    case aiAssistant
    case financialHealthInsights
    case whatIfSimulator
    case advancedWealthTracking

    /// Whether this feature requires an active Pro subscription.
    public var requiresPro: Bool {
        switch self {
        case .coreTransactions, .accounts, .basicBudgets, .csvExport:
            false
        case .advancedAnalytics, .forecasting, .aiAssistant,
             .financialHealthInsights, .whatIfSimulator, .advancedWealthTracking:
            true
        }
    }
}

/// Protocol abstracting StoreKit 2 entitlement checks for testable commercial gating.
public protocol EntitlementProviding: Sendable {
    func currentTier() async -> SubscriptionTier
    func hasAccess(to feature: CommercialFeature) async -> Bool
}

/// Default offline-safe entitlement evaluator enforcing the rule that Free features
/// and user-owned data remain accessible regardless of subscription state.
public struct EntitlementEvaluator: Sendable {
    public init() {}

    public func isAllowed(_ feature: CommercialFeature, for tier: SubscriptionTier) -> Bool {
        guard feature.requiresPro else { return true }
        return tier == .pro
    }
}
