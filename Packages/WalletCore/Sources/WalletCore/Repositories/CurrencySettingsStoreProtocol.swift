import Foundation

/// Protocol for persisting and loading user currency preferences.
public protocol CurrencySettingsStoreProtocol: Sendable {
    func load() -> CurrencySettings
    func save(_ settings: CurrencySettings)
}
