import SwiftUI
import WalletCore

/// Day-grouped, searchable, paginated list of manual and ingested transactions.
public struct TransactionsListView: View {
    @State private var viewModel: TransactionsListViewModel
    @State private var showingEditor = false
    @State private var editingTransaction: TransactionSnapshot?

    /// Creates a transactions list view.
    public init(viewModel: TransactionsListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SearchField(text: $viewModel.searchText, placeholder: "Search merchant or note")
                    .padding(.horizontal, SpacingTokens.md)
                    .padding(.vertical, SpacingTokens.sm)
                    .onChange(of: viewModel.searchText) {
                        Task { await viewModel.loadInitial() }
                    }

                kindFilterBar

                if viewModel.dayGroups.isEmpty, !viewModel.isLoading {
                    WTEmptyState(
                        systemImage: "tray",
                        title: "No Transactions",
                        message: "Tap + to record an expense, income, or transfer.",
                        actionTitle: "Add Transaction"
                    ) {
                        showingEditor = true
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    transactionsList
                }
            }
            .background(ColorTokens.background)
            .navigationTitle("Transactions")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingTransaction = nil
                        showingEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add transaction")
                }
            }
            .overlay(alignment: .bottom) {
                if viewModel.undoCandidate != nil {
                    ToastBanner(
                        message: "Transaction deleted (tap to undo)",
                        style: .info
                    ) {
                        Task { await viewModel.undoDelete() }
                    }
                    .padding(SpacingTokens.md)
                }
            }
            .task {
                await viewModel.loadInitial()
            }
        }
    }

    private var kindFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: SpacingTokens.xs) {
                filterChip(title: "All", kind: nil)
                filterChip(title: "Expense", kind: .expense)
                filterChip(title: "Income", kind: .income)
                filterChip(title: "Transfer", kind: .transfer)
            }
            .padding(.horizontal, SpacingTokens.md)
            .padding(.bottom, SpacingTokens.sm)
        }
    }

    private func filterChip(title: String, kind: TransactionKind?) -> some View {
        CategoryChip(
            title: title,
            systemImage: kind == nil
                ? "line.3.horizontal.decrease.circle"
                :
                (kind == .expense ? "arrow.up.right" :
                    (kind == .income ? "arrow.down.left" : "arrow.left.arrow.right")),
            isSelected: viewModel.selectedKind == kind
        ) {
            viewModel.selectedKind = kind
            Task { await viewModel.loadInitial() }
        }
    }

    private var transactionsList: some View {
        List {
            ForEach(viewModel.dayGroups) { group in
                Section {
                    ForEach(group.transactions) { tx in
                        TransactionRowView(transaction: tx)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    Task { await viewModel.delete(tx) }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .onTapGesture {
                                editingTransaction = tx
                                showingEditor = true
                            }
                    }
                } header: {
                    Text(group.date.formatted(date: .abbreviated, time: .omitted))
                        .font(TypographyTokens.caption)
                        .foregroundStyle(ColorTokens.textSecondary)
                }
            }

            if viewModel.hasMore {
                Button("Load More") {
                    Task { await viewModel.loadMore() }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .listStyle(.insetGrouped)
    }
}

#Preview("Light") {
    let repo = InMemoryTransactionRepository(initialTransactions: [
        TransactionSnapshot(
            kind: .expense,
            money: Money(amount: 1250, currency: .lkr),
            accountID: UUID(),
            merchant: "Keells Supermarket"
        )
    ])
    TransactionsListView(viewModel: TransactionsListViewModel(repository: repo))
}
