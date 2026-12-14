import Foundation

/// In-memory currency settings store for unit tests and previews.
public final class InMemoryCurrencySettingsStore: CurrencySettingsStoreProtocol {
    private var settings: CurrencySettings
    private let lock = NSLock()

    /// Creates an in-memory currency settings store.
    public init(initialSettings: CurrencySettings = .default) {
        settings = initialSettings
    }

    public func load() -> CurrencySettings {
        lock.withLock { settings }
    }

    public func save(_ settings: CurrencySettings) {
        lock.withLock { self.settings = settings }
    }
}

extension InMemoryCurrencySettingsStore: @unchecked Sendable {}
