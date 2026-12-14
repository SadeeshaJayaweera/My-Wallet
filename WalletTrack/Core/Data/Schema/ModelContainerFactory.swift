import SwiftData

/// Factory for creating the app's persistent or in-memory SwiftData container.
public enum ModelContainerFactory {
    /// Creates a `ModelContainer` configured with `WalletTrackSchemaV1`
    /// and `WalletTrackMigrationPlan`.
    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: WalletTrackSchemaV1.self)
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: inMemory
        )
        return try ModelContainer(
            for: schema,
            migrationPlan: WalletTrackMigrationPlan.self,
            configurations: [configuration]
        )
    }
}
