# WalletTrack 2.0 — Backup Security

**Last Updated:** 2026-12-22

## Archive Format (`BackupArchive` v2)
- **Entities Included:** Accounts, categories, transactions, tags, budgets, goals, recurring rules, parsed messages, currency settings, `schemaVersion`, `exportedAt`.
- **Integrity Verification:** Canonical sorted-keys ISO-8601 JSON encoded and hashed with SHA-256 (`contentDigestSHA256`). Any modification causes `BackupValidationError.integrityCheckFailed`.
- **Backward Compatibility:** Schema v1 archives (accounts, categories, transactions) remain decodable.

## Encryption (`BackupEncryptor`)
- **Algorithm:** AES-256-GCM authenticated encryption via Apple `CryptoKit`.
- **Salt:** 32 random bytes per archive from `SecRandomCopyBytes`.
- **Key Derivation:** HKDF-SHA256 with domain-separation info string `com.sadeeshajayaweera.wallettrack.backup.v1`.
- **File Protection:** Temporary export files are written with `[.atomic, .completeFileProtection]`.
- **Failure Behavior:** Empty passphrase, malformed envelopes, unsupported versions, and failed authentication tags throw explicit typed errors (`BackupCryptoError`, `BackupValidationError`).

## Limitations & Planned Hardening
- HKDF is fast by design; users should choose strong passphrases. A future iteration should adopt a memory-hard or iterated KDF (PBKDF2/Argon2) inside a new envelope version (`formatVersion = 2`).
- Restore UI with preview confirmation and atomic SwiftData transaction rollback is planned as the next Phase 0 increment.
