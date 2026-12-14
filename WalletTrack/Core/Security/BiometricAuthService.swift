import Foundation
import LocalAuthentication

/// Protocol for Face ID / Touch ID / device passcode authentication.
public protocol BiometricAuthServing: Sendable {
    /// Prompts the user to authenticate and returns `true` on success.
    func authenticate(reason: String) async -> Bool
}

/// `LocalAuthentication`-backed biometric/passcode authentication service.
public struct BiometricAuthService: BiometricAuthServing {
    public init() {}

    public func authenticate(reason: String) async -> Bool {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            return false
        }
        return await (try? context.evaluatePolicy(
            .deviceOwnerAuthentication,
            localizedReason: reason
        )) ?? false
    }
}
