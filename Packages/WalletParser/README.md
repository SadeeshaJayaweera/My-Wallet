# WalletParser

Pure-Swift SMS parsing engine for WalletTrack.

## Goals
- Zero UI (`SwiftUI`/`UIKit`) and zero persistence (`SwiftData`) dependencies.
- Deterministic, unit-tested extraction of amount, currency, direction, account hint, balance, merchant, reference ID, and date/time.
- Versioned JSON bank template registry with generic fallback.
- Confidence scoring to separate auto-accepted parses from low-confidence items needing user review.

## Non-Goals
- Direct SMS inbox access (impossible on iOS; messages arrive via App Intents / Shortcuts or Share Sheet).
- Network calls or third-party analytics.
- Persisting or logging raw message bodies.
