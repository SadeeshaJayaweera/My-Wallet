import Foundation
import Security

/// Protocol for storing and retrieving small secrets in the iOS Keychain.
public protocol KeychainStoring: Sendable {
    func save(_ data: Data, forKey key: String) throws
    func load(forKey key: String) -> Data?
    func delete(forKey key: String)
}

/// Keychain storage using `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`.
public struct KeychainStore: KeychainStoring {
    private let service: String

    public init(service: String = "com.sadeeshajayaweera.wallettrack") {
        self.service = service
    }

    public func save(_ data: Data, forKey key: String) throws {
        delete(forKey: key)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }

    public func load(forKey key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    public func delete(forKey key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
    }
}
