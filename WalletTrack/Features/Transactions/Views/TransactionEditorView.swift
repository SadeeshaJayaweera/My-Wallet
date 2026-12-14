import SwiftUI
import WalletCore

/// Sheet view for adding or editing a manual expense, income, or transfer.
public struct TransactionEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: TransactionEditorViewModel
    private let accounts: [AccountSnapshot]
    private let categories: [CategorySnapshot]
    private let onSaved: () -> Void

    /// Creates a transaction editor view.
    public init(
        viewModel: TransactionEditorViewModel,
        accounts: [AccountSnapshot],
        categories: [CategorySnapshot],
        onSaved: @escaping () -> Void = {}
    ) {
        _viewModel = State(initialValue: viewModel)
        self.accounts = accounts
        self.categories = categories
        self.onSaved = onSaved
    }

    public var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Type", selection: $viewModel.kind) {
                        Text("Expense").tag(TransactionKind.expense)
                        Text("Income").tag(TransactionKind.income)
                        Text("Transfer").tag(TransactionKind.transfer)
                    }
                    .pickerStyle(.segmented)
                }

                Section("Amount") {
                    AmountLabel(
                        amount: viewModel.keypad.decimalValue,
                        currencyCode: viewModel.currency.rawValue,
                        kind: amountKind
                    )
                    .frame(maxWidth: .infinity, alignment: .center)

                    AmountKeypadView(keypad: $viewModel.keypad)
                }

                Section("Details") {
                    Picker("Account", selection: $viewModel.accountID) {
                        Text("Select Account").tag(UUID?.none)
                        ForEach(accounts) { account in
                            Text(account.name).tag(UUID?.some(account.id))
                        }
                    }

                    if viewModel.kind == .transfer {
                        Picker("To Account", selection: $viewModel.destinationAccountID) {
                            Text("Select Destination").tag(UUID?.none)
                            ForEach(accounts) { account in
                                Text(account.name).tag(UUID?.some(account.id))
                            }
                        }
                    } else {
                        Picker("Category", selection: $viewModel.categoryID) {
                            Text("Uncategorized").tag(UUID?.none)
                            ForEach(filteredCategories) { category in
                                Text(category.name).tag(UUID?.some(category.id))
                            }
                        }
                    }

                    DatePicker("Date & Time", selection: $viewModel.occurredAt)
                    TextField("Merchant or Payee", text: $viewModel.merchant)
                    TextField("Note", text: $viewModel.note, axis: .vertical)
                        .lineLimit(2 ... 4)
                }

                if let error = viewModel.validationError {
                    Section {
                        Text(error)
                            .font(TypographyTokens.caption)
                            .foregroundStyle(ColorTokens.expenseRed)
                    }
                }
            }
            .navigationTitle("Transaction")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            if await viewModel.save() {
                                onSaved()
                                dismiss()
                            }
                        }
                    }
                    .disabled(viewModel.isSaving)
                }
            }
        }
    }

    private var filteredCategories: [CategorySnapshot] {
        categories.filter { $0.kind == viewModel.kind }
    }

    private var amountKind: AmountDisplayKind {
        switch viewModel.kind {
        case .expense: .expense
        case .income: .income
        case .transfer: .transfer
        }
    }
}

#Preview("Light") {
    let account = AccountSnapshot(name: "Cash", type: .cash, currency: .lkr)
    let vm = TransactionEditorViewModel(
        defaultAccountID: account.id,
        transactionRepository: InMemoryTransactionRepository()
    )
    TransactionEditorView(
        viewModel: vm,
        accounts: [account],
        categories: DefaultSeedData.categories()
    )
}
