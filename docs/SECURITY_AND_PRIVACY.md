# Security & Privacy

- **Biometric Lock** (`BiometricAuthService`): Face ID / Touch ID / device passcode via `LocalAuthentication`.
- **Keychain** (`KeychainStore`): stores secrets with `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`.
- **App-Switcher Privacy** (`PrivacyBlurModifier`): blurs financial screens when `scenePhase != .active`.
- **Privacy Manifest** (`PrivacyInfo.xcprivacy`): declares `NSPrivacyTracking = false` and `UserDefaults` (`CA92.1`).
