import SwiftData
import SwiftUI

/// Application entry point configuring offline-first SwiftData persistence.
@main
struct WalletTrackApp: App {
    private let dependencies: AppDependencies

    init() {
        BudgetNotificationScheduler.shared.configure()
        do {
            dependencies = try AppDependencies(inMemory: false)
            WalletTrackLogger.app.info("Initialized persistent AppDependencies")
        } catch {
            WalletTrackLogger.data.error(
                "Persistent store failed; falling back to memory: \(error.localizedDescription)"
            )
            do {
                dependencies = try AppDependencies(inMemory: true)
            } catch {
                preconditionFailure("SwiftData container failed: \(error.localizedDescription)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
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
        .modelContainer(dependencies.modelContainer)
    }
}
