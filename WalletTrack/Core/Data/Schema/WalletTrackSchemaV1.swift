import SwiftData

/// Version 1 of the WalletTrack SwiftData schema.
public enum WalletTrackSchemaV1: VersionedSchema {
    public static var versionIdentifier: Schema.Version {
        Schema.Version(1, 0, 0)
    }

    public static var models: [any PersistentModel.Type] {
        [
            AccountModel.self,
            TransactionModel.self,
            CategoryModel.self,
            TagModel.self,
            BudgetModel.self,
            GoalModel.self,
            RecurringRuleModel.self,
            ParsedMessageModel.self
        ]
    }
}
