import SwiftData

/// Migration plan for WalletTrack's SwiftData store across schema versions.
public enum WalletTrackMigrationPlan: SchemaMigrationPlan {
    public static var schemas: [any VersionedSchema.Type] {
        [WalletTrackSchemaV1.self]
    }

    public static var stages: [MigrationStage] {
        []
    }
}
