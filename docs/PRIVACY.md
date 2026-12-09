# WalletTrack Privacy Policy & Guarantees

## Core Principles

1. **100% Offline-First**: All financial records, budgets, goals, and rules
   reside exclusively on the user's device in SwiftData.
2. **Zero Third-Party Telemetry**: No crash-reporting, ad, or analytics SDKs
   are linked into WalletTrack.
3. **No Raw SMS Logging**: Alert text passed from Apple Shortcuts or the Share
   Sheet is parsed in memory and never written to system logs (`os.Logger`
   redacts message bodies) or committed to version control.
4. **No Direct SMS Inbox Access**: iOS provides no SMS inbox API; ingestion uses
   user-configured Shortcuts Personal Automations, Share Sheet, or clipboard.
5. **Minimal Identifiers**: Bank parser outputs retain only last-4 card or
   account digits and discard full account numbers.
6. **Optional CloudKit Sync (Future)**: Any future sync will use the user's
   private iCloud database with explicit opt-in.
