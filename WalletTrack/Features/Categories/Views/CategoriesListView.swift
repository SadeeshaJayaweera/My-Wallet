import SwiftUI
import WalletCore

/// Displays expense/income categories and user-defined tags.
public struct CategoriesListView: View {
    @State private var viewModel: CategoriesAndTagsViewModel

    /// Creates a categories list view.
    public init(viewModel: CategoriesAndTagsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            List {
                Section("Categories") {
                    ForEach(viewModel.categories) { category in
                        HStack(spacing: SpacingTokens.md) {
                            CategoryIcon(
                                systemImage: category.iconName,
                                tint: ColorTokens.accent
                            )
                            Text(category.name)
                                .font(TypographyTokens.body)
                                .foregroundStyle(ColorTokens.textPrimary)
                            Spacer()
                            WTBadge(category.kind.rawValue.capitalized, variant: .neutral)
                        }
                    }
                }

                Section("Tags") {
                    ForEach(viewModel.tags) { tag in
                        HStack {
                            Text("#\(tag.name)")
                                .font(TypographyTokens.body)
                                .foregroundStyle(ColorTokens.textPrimary)
                            Spacer()
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                Task { await viewModel.deleteTag(id: tag.id) }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Categories & Tags")
            .task {
                await viewModel.load()
            }
        }
    }
}

#Preview("Light") {
    let catRepo = InMemoryCategoryRepository(initialCategories: DefaultSeedData.categories())
    let tagRepo = InMemoryTagRepository(initialTags: [TagSnapshot(name: "Travel")])
    let txRepo = InMemoryTransactionRepository()
    CategoriesListView(
        viewModel: CategoriesAndTagsViewModel(
            categoryRepository: catRepo,
            tagRepository: tagRepo,
            transactionRepository: txRepo
        )
    )
}
