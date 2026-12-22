# WalletTrack 2.0 — Threat Model

**Last Updated:** 2026-12-22
**Branch:** `phase/18-reliability`

## 1. Assets Protected
- Financial transaction history, amounts, currencies, merchants, notes, receipt images.
- Account metadata, balances, and masked last-4 digits (full account/card numbers are never stored).
- Budgets, savings goals, recurring rules, and categories.
- User backup passphrases and exported archive files.
- Optional future cloud AI credentials (none are currently embedded or shipped).

## 2. Threat Scenarios & Mitigations

| Threat | Impact | Current Mitigation | Status |
| --- | --- | --- | --- |
| Silent data loss from DB init failure | Critical | `PersistenceState` blocks silent in-memory fallback and shows `PersistenceFailureView` with diagnostic code and retry. | Implemented (Phase 0) |
| Shoulder-surfing / app-switcher leakage | High | `PrivacyBlurModifier` attached to root scene when `wallettrack.privacyBlurEnabled` is enabled. | Implemented (Phase 0) |
| Unauthorized device access | High | `BiometricAuthService` (`LAContext`) app-lock gate in `WalletTrackApp` when `wallettrack.biometricLockEnabled` is enabled. | Implemented (Phase 0) |
| Plaintext backup theft or tampering | High | `BackupEncryptor` uses AES-256-GCM with random 32-byte salt + HKDF-SHA256; `BackupArchive` v2 carries SHA-256 digest. | Implemented (Phase 0) |
| Sensitive data in diagnostic logs | High | `ParserLogger` redacts SMS bodies to character counts; `WalletTrackLogger` avoids logging raw financial records or passphrases. | Implemented |
| Hardcoded API secrets | High | Zero cloud AI API keys embedded in the iOS binary. Future cloud AI must use a backend proxy. | Enforced |
| Tampered or incompatible backup restore | Medium | `validateBackup(_:)` checks schema version bounds and SHA-256 digest; `restorePreview(...)` detects duplicates before import. | Implemented (Phase 0) |

## 3. Open Security Work
- Password-based key stretching upgrade (evaluate PBKDF2/Argon2 in addition to HKDF when user passphrases may be short).
- Automated security tests verifying backup tampering, wrong passphrase, and biometric lock lifecycle.
- Threat model update prior to enabling CloudKit sync or optional backend-mediated Cloud AI.
