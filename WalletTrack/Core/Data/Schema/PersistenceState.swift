import Foundation
import SwiftUI

/// Explicit startup state for WalletTrack's persistent SwiftData store.
///
/// Prevents silent fallback to an in-memory container when persistent storage fails,
/// ensuring users never unknowingly write transactions to volatile memory.
@MainActor
enum PersistenceState {
    case ready(AppDependencies)
    case failed(PersistenceFailure)
}

/// Privacy-safe diagnostic details for a persistent store initialization failure.
struct PersistenceFailure: Equatable {
    let diagnosticCode: String
    let message: String

    static func from(error: Error) -> PersistenceFailure {
        let nsError = error as NSError
        return PersistenceFailure(
            diagnosticCode: "\(nsError.domain):\(nsError.code)",
            message: "WalletTrack could not open your local encrypted database. "
                + "No existing financial data was modified or deleted."
        )
    }
}

/// User-facing recovery screen shown when persistent storage cannot be initialized.
struct PersistenceFailureView: View {
    let failure: PersistenceFailure
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: SpacingTokens.lg) {
            Image(systemName: "externaldrive.badge.exclamationmark")
                .font(.system(size: 52))
                .foregroundStyle(ColorTokens.warning)
                .accessibilityHidden(true)

            Text("Storage Unavailable")
                .font(TypographyTokens.titleMedium)
                .foregroundStyle(ColorTokens.textPrimary)

            Text(failure.message)
                .font(TypographyTokens.body)
                .foregroundStyle(ColorTokens.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, SpacingTokens.lg)

            Text("Diagnostic Code: \(failure.diagnosticCode)")
                .font(TypographyTokens.caption)
                .foregroundStyle(ColorTokens.textSecondary)
                .monospacedDigit()
                .textSelection(.enabled)

            PrimaryButton("Try Again", action: onRetry)
                .padding(.horizontal, SpacingTokens.lg)
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ColorTokens.background)
        .accessibilityElement(children: .contain)
    }
}

#Preview("Failure") {
    PersistenceFailureView(
        failure: PersistenceFailure(
            diagnosticCode: "NSCocoaErrorDomain:134110",
            message: "WalletTrack could not open your local encrypted database. "
                + "No existing financial data was modified or deleted."
        ),
        onRetry: {}
    )
}
