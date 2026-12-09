import SwiftData
import SwiftUI

/// Persistent schema anchor used to verify SwiftData initialization before
/// domain models are introduced in Phase 2.
@Model
final class SchemaAnchor {
    /// Timestamp when the schema anchor was created.
    var createdAt: Date

    /// Creates a new schema anchor record.
    init(createdAt: Date = .now) {
        self.createdAt = createdAt
    }
}

/// Application entry point configuring offline-first SwiftData persistence.
@main
struct WalletTrackApp: App {
    private let modelContainer: ModelContainer

    init() {
        let schema = Schema([SchemaAnchor.self])
        let persistentConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [persistentConfig])
            WalletTrackLogger.app.info("Initialized persistent SwiftData container")
        } catch {
            WalletTrackLogger.data.error(
                "Persistent store failed; falling back to memory: \(error.localizedDescription)"
            )
            let memoryConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            do {
                modelContainer = try ModelContainer(for: schema, configurations: [memoryConfig])
            } catch {
                preconditionFailure("SwiftData container failed: \(error.localizedDescription)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            Text(String(localized: "app.title"))
                .font(.title2)
                .padding()
        }
        .modelContainer(modelContainer)
    }
}
