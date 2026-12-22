import CryptoKit
import Foundation

/// Errors thrown when encrypting or decrypting a WalletTrack backup archive.
public enum BackupCryptoError: Error, Equatable, Sendable {
    case emptyPassphrase
    case invalidEnvelope
    case decryptionFailed
}

/// Encrypted envelope wrapping an AES-GCM sealed `BackupArchive` payload.
public struct EncryptedBackupEnvelope: Codable, Sendable, Equatable {
    public static let formatVersion = 1

    public let version: Int
    public let salt: Data
    public let combinedCiphertext: Data

    public init(version: Int = formatVersion, salt: Data, combinedCiphertext: Data) {
        self.version = version
        self.salt = salt
        self.combinedCiphertext = combinedCiphertext
    }
}

/// Provides AES-256-GCM authenticated encryption for offline WalletTrack backup archives.
///
/// Uses a random 32-byte salt and HKDF-SHA256 key derivation per archive so identical
/// passphrases produce distinct symmetric keys and tampered bytes fail authentication.
public struct BackupEncryptor: Sendable {
    private static let saltLength = 32
    private static let info = Data("com.sadeeshajayaweera.wallettrack.backup.v1".utf8)

    public init() {}

    /// Encrypts `plaintext` with a user-supplied `passphrase` into a JSON-encodable envelope.
    public func encrypt(_ plaintext: Data, passphrase: String) throws -> Data {
        guard !passphrase.isEmpty else {
            throw BackupCryptoError.emptyPassphrase
        }
        let salt = try generateSalt()
        let key = deriveKey(passphrase: passphrase, salt: salt)
        let sealedBox = try AES.GCM.seal(plaintext, using: key)
        guard let combined = sealedBox.combined else {
            throw BackupCryptoError.invalidEnvelope
        }
        let envelope = EncryptedBackupEnvelope(salt: salt, combinedCiphertext: combined)
        return try JSONEncoder().encode(envelope)
    }

    /// Decrypts an encrypted backup envelope using `passphrase`.
    public func decrypt(_ envelopeData: Data, passphrase: String) throws -> Data {
        guard !passphrase.isEmpty else {
            throw BackupCryptoError.emptyPassphrase
        }
        let envelope: EncryptedBackupEnvelope
        do {
            envelope = try JSONDecoder().decode(EncryptedBackupEnvelope.self, from: envelopeData)
        } catch {
            throw BackupCryptoError.invalidEnvelope
        }
        guard envelope.version == EncryptedBackupEnvelope.formatVersion else {
            throw BackupCryptoError.invalidEnvelope
        }
        let key = deriveKey(passphrase: passphrase, salt: envelope.salt)
        do {
            let sealedBox = try AES.GCM.SealedBox(combined: envelope.combinedCiphertext)
            return try AES.GCM.open(sealedBox, using: key)
        } catch {
            throw BackupCryptoError.decryptionFailed
        }
    }

    private func deriveKey(passphrase: String, salt: Data) -> SymmetricKey {
        let inputKey = SymmetricKey(data: Data(passphrase.utf8))
        return HKDF<SHA256>.deriveKey(
            inputKeyMaterial: inputKey,
            salt: salt,
            info: Self.info,
            outputByteCount: 32
        )
    }

    private func generateSalt() throws -> Data {
        var bytes = [UInt8](repeating: 0, count: Self.saltLength)
        let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        guard status == errSecSuccess else {
            throw BackupCryptoError.invalidEnvelope
        }
        return Data(bytes)
    }
}
