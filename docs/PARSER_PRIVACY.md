# WalletParser Privacy Rule

1. **Never log raw SMS bodies**: `WalletParser` uses a dedicated redacting logger (`ParserLogger`) that strips message text and emits only structural metadata (outcome, confidence, template ID, character count).
2. **Never commit real bank messages**: All test fixtures in `Packages/WalletParser/Tests/` must be synthetic or thoroughly anonymized (masked account numbers, synthetic merchant names, synthetic reference IDs).
3. **Zero network / zero persistence**: `WalletParser` is a pure in-memory transformation module.
