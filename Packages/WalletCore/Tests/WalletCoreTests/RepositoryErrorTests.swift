import Testing
@testable import WalletCore

@Suite("RepositoryError Tests")
struct RepositoryErrorTests {
    @Test
    func errorDescriptionsAreNonEmptyAndDescriptive() {
        let account = AccountSnapshot(
            name: "Cash",
            type: .cash,
            currency: .lkr
        )
        let notFound = RepositoryError.notFound(entity: "Account", id: account.id)
        let duplicate = RepositoryError.duplicate(entity: "Category", reason: "Food already exists")
        let invalid = RepositoryError.invalidInput("Amount must be positive")
        let failure = RepositoryError.persistenceFailure("Disk full")

        #expect(notFound.errorDescription?.contains("Account") == true)
        #expect(duplicate.errorDescription?.contains("Category") == true)
        #expect(invalid.errorDescription?.contains("Amount must be positive") == true)
        #expect(failure.errorDescription?.contains("Disk full") == true)
    }
}
