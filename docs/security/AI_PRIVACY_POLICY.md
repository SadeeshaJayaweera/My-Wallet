# WalletTrack 2.0 — AI Privacy Policy

**Last Updated:** 2026-12-22

## Core Commitments
- **Offline-first deterministic calculations:** Account balances, net worth, budgets, debt payoff, and cash-flow sums always come from tested `WalletCore`/`WalletForecasting` services — never from LLM guesswork.
- **Explicit Cloud AI consent:** `AIOrchestrator` blocks any cloud provider request with `AIOrchestratorError.cloudConsentRequired` unless `allowCloudAI` is explicitly `true`.
- **Automatic redaction:** `AIContextRedactor` strips account-like digit sequences (`>= 6` digits) and email addresses before any cloud request leaves the device.
- **No embedded API secrets:** Zero third-party AI API keys are stored inside the iOS binary. Any future cloud AI integration must use an authenticated backend proxy.
- **Epistemic transparency:** Every `AIAssistantResponse` is labeled as `.recordedFact`, `.estimate`, or `.hypotheticalScenario`.
