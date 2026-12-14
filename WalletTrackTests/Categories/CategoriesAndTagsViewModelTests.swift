import Foundation
import Testing
@testable import WalletCore
@testable import WalletTrack

@Suite("CategoriesAndTagsViewModel Tests")
struct CategoriesAndTagsViewModelTests {
    @Test
    @MainActor
    func loadsSavesMergesCategoriesAndDeletesTags() async {
        let oldCat = CategorySnapshot(
            name: "Fast Food",
            iconName: "fork.knife",
            colorToken: "expenseRed",
            kind: .expense
        )
        let dining = CategorySnapshot(
            name: "Dining",
            iconName: "fork.knife",
            colorToken: "expenseRed",
            kind: .expense
        )
        let tag = TagSnapshot(name: "Travel")
        let catRepo = InMemoryCategoryRepository(initialCategories: [oldCat, dining])
        let tagRepo = InMemoryTagRepository(initialTags: [tag])
        let txRepo = InMemoryTransactionRepository(initialTransactions: [
            TransactionSnapshot(
                kind: .expense,
                money: Money(amount: 400, currency: .lkr),
                accountID: UUID(),
                categoryID: oldCat.id
            )
        ])

        let vm = CategoriesAndTagsViewModel(
            categoryRepository: catRepo,
            tagRepository: tagRepo,
            transactionRepository: txRepo
        )

        await vm.load()
        #expect(vm.categories.count == 2)
        #expect(vm.tags.count == 1)

        await vm.deleteCategory(id: oldCat.id, reassignTo: dining.id)
        #expect(vm.categories.map(\.id) == [dining.id])

        await vm.deleteTag(id: tag.id)
        #expect(vm.tags.isEmpty)
    }
}
