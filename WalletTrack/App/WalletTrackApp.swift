import SwiftData
import SwiftUI

/// Application entry point configuring offline-first SwiftData persistence
/// with explicit failure recovery, biometric app lock, and privacy blur.
@main
struct WalletTrackApp: App {
    @AppStorage("wallettrack.hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("wallettrack.biometricLockEnabled") private var biometricLockEnabled = false
    @AppStorage("wallettrack.privacyBlurEnabled") private var privacyBlurEnabled = true
    @AppStorage(AppAppearance.storageKey) private var theme = AppAppearance.system.rawValue

    @Environment(\.scenePhase) private var scenePhase
    @State private var persistenceState: PersistenceState
    @State private var isUnlocked = false
    @State private var isAuthenticating = false

    private let biometricService: any BiometricAuthServing = BiometricAuthService()

    init() {
        #if DEBUG
            if CommandLine.arguments.contains("-resetOnboarding") {
                UserDefaults.standard.removeObject(forKey: "wallettrack.hasCompletedOnboarding")
            }
        #endif
        BudgetNotificationScheduler.shared.configure()
        _persistenceState = State(initialValue: Self.initializeDependencies())
    }

    var body: some Scene {
        WindowGroup {
            contentView
                .preferredColorScheme(currentAppearance.colorScheme)
                .privacyBlur(enabled: privacyBlurEnabled)
                .onAppear {
                    currentAppearance.applyToAllWindows()
                }
                .onChange(of: theme) { _, newValue in
                    AppAppearance.from(storedValue: newValue).applyToAllWindows()
                }
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .background, biometricLockEnabled {
                        isUnlocked = false
                    } else if newPhase == .active {
                        currentAppearance.applyToAllWindows()
                        Task { await unlockIfNeeded() }
                    }
                }
                .task {
                    await unlockIfNeeded()
                }
        }
    }

    @ViewBuilder
    private var contentView: some View {
        switch persistenceState {
        case let .ready(dependencies):
            if !hasCompletedOnboarding {
                OnboardingView {
                    hasCompletedOnboarding = true
                }
            } else if biometricLockEnabled, !isUnlocked {
                appLockView
            } else {
                RootTabView()
                    .environment(dependencies)
                    .modelContainer(dependencies.modelContainer)
                    .task {
                        do {
                            try await dependencies.dataSeeder.seedIfNeeded()
                        } catch {
                            WalletTrackLogger.data.error(
                                "Initial data seeding failed: \(error.localizedDescription)"
                            )
                        }
                    }
            }
        case let .failed(failure):
            PersistenceFailureView(failure: failure) {
                persistenceState = Self.initializeDependencies()
            }
        }
    }

    private var appLockView: some View {
        VStack(spacing: SpacingTokens.lg) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 52))
                .foregroundStyle(ColorTokens.accent)
                .accessibilityHidden(true)

            Text("WalletTrack Locked")
                .font(TypographyTokens.titleMedium)
                .foregroundStyle(ColorTokens.textPrimary)

            PrimaryButton("Unlock") {
                Task { await unlockIfNeeded(forcePrompt: true) }
            }
            .padding(.horizontal, SpacingTokens.lg)
        }
        .padding(SpacingTokens.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ColorTokens.background)
    }

    private var currentAppearance: AppAppearance {
        AppAppearance.from(storedValue: theme)
    }

    private static func initializeDependencies() -> PersistenceState {
        do {
            let dependencies = try AppDependencies(inMemory: false)
            WalletTrackLogger.app.info("Initialized persistent AppDependencies")
            return .ready(dependencies)
        } catch {
            let failure = PersistenceFailure.from(error: error)
            WalletTrackLogger.data.error(
                "Persistent store initialization failed (\(failure.diagnosticCode))"
            )
            return .failed(failure)
        }
    }

    private func unlockIfNeeded(forcePrompt: Bool = false) async {
        guard biometricLockEnabled else {
            isUnlocked = true
            return
        }
        if isUnlocked || isAuthenticating { return }
        if !forcePrompt, scenePhase != .active { return }

        isAuthenticating = true
        defer { isAuthenticating = false }
        let authenticated = await biometricService.authenticate(
            reason: "Unlock WalletTrack to view your financial records."
        )
        if authenticated {
            isUnlocked = true
        }
    }
}
