# WalletTrack 2.0 — Data Flow

**Last Updated:** 2026-12-22

## 1. Local Offline-First Flow
1. User enters transactions manually or invokes `LogTransactionFromMessageIntent` via Apple Shortcuts.
2. `WalletMessageParser` normalizes, classifies, extracts fields (never persisting full account/card numbers), and scores confidence using the user-configured `ConfidenceScorer.threshold`.
3. Accepted records persist locally in SwiftData (`WalletTrackSchemaV1`) via `@ModelActor` repositories.
4. No third-party analytics SDKs or tracking domains are included (`PrivacyInfo.xcprivacy`).

## 2. Export & Backup Flow
1. `ExportAndBackupView` reads domain snapshots via `AppDependencies` repositories.
2. `TransactionExporter` produces RFC 4180 CSV or canonical sorted-keys `BackupArchive` v2 JSON with a SHA-256 content digest.
3. When encryption is enabled (default: ON), `BackupEncryptor` seals the archive with AES-256-GCM before writing to temporary storage with `.completeFileProtection`.
4. The file leaves the device only when the user explicitly selects a destination in the iOS `ShareLink` sheet.

## 3. External Data Boundaries
- **Cloud AI:** Not enabled. Future integration requires explicit user opt-in, data minimization, and a secure backend proxy.
- **iCloud Sync:** Toggle exists in `SettingsView`, but sync engine is planned for a later phase and does not currently upload data.
