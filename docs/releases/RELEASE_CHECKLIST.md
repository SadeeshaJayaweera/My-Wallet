# WalletTrack 2.0 — Release Checklist

- [ ] All 5 SwiftPM test suites pass (`WalletCore`, `WalletParser`, `WalletIntelligence`, `WalletForecasting`, `WalletAI`).
- [ ] `swiftformat` and `swiftlint` pass with zero violations.
- [ ] GitHub Actions CI (`build-and-test`) passes on `main`.
- [ ] Verified persistent-store failure recovery UI (`PersistenceFailureView`).
- [ ] Verified encrypted backup export, tamper rejection, and duplicate-safe restore preview.
- [ ] StoreKit 2 product IDs configured and tested via StoreKit configuration file.
- [ ] Final Privacy Policy and Terms of Service URLs published (no placeholders).
- [ ] `PrivacyInfo.xcprivacy` and App Store privacy nutrition labels reviewed.
- [ ] Signed TestFlight build verified on physical iPhone hardware (Face ID, Shortcuts automation, Share Sheet).
- [ ] Human approval granted before App Store submission.
