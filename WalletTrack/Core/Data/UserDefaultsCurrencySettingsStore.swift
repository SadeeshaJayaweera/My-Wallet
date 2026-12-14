import Foundation
import WalletCore

/// UserDefaults-backed persistence store for `CurrencySettings`.
public final class UserDefaultsCurrencySettingsStore: CurrencySettingsStoreProtocol {
    private enum Keys {
        static let settings = "wallettrack.currency_settings"
    }

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    /// Creates a UserDefaults-backed currency settings store.
    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func load() -> CurrencySettings {
        guard let data = userDefaults.data(forKey: Keys.settings),
              let decoded = try? decoder.decode(CurrencySettings.self, from: data)
        else {
            return .default
        }
        return decoded
    }

    public func save(_ settings: CurrencySettings) {
        guard let data = try? encoder.encode(settings) else {
            return
        }
        userDefaults.set(data, forKey: Keys.settings)
    }
}

extension UserDefaultsCurrencySettingsStore: @unchecked Sendable {}
