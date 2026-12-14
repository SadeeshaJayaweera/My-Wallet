# Ingestion Pipeline

WalletTrack ingests bank transaction alerts through three Apple-sanctioned routes:

1. **Shortcuts Personal Automation + App Intents** (`LogTransactionFromMessageIntent`):
   - Users configure a Personal Automation ("When I get a message" from their bank's Sender ID) with **Run Immediately** enabled.
   - Guided in-app via `ShortcutsAutomationGuideView`.
2. **Paste-from-Clipboard / Share Sheet** (`PasteMessageSheet`):
   - Fallback for messages missed by automation.
3. **Manual Entry** (`TransactionEditorView`):
   - Always available.

## Deduplication
`MessageDeduplicator` in `WalletCore` prevents duplicate entries by checking:
- Exact case-insensitive `referenceID` match, or
- Matching `extractedAmount` within a configurable 15-minute (`900s`) time window.
