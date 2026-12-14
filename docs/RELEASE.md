# Release Engineering

- **Fastlane** (`fastlane/Fastfile`, `fastlane/Appfile`):
  - `fastlane test`: runs `./scripts/test.sh`.
  - `fastlane beta`: increments build number, archives `WalletTrack.xcodeproj`, and uploads to TestFlight.
- **Code Signing**: configure `FASTLANE_APPLE_ID`, `FASTLANE_TEAM_ID`, and App Store Connect API key in CI secrets.
