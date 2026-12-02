import SwiftUI

struct ExpenseListView: View {
    @Bindable var viewModel: SpendWiseViewModel
    @State private var searchText = ""
    @State private var selectedCategory: String = "All"
    @State private var showingAddExpense = false
    @State private var editingExpense: Expense?

    private var filteredExpenses: [Expense] {
        viewModel.expenses.filter { expense in
            let matchesSearch = searchText.isEmpty ||
                expense.title.localizedCaseInsensitiveContains(searchText) ||
                expense.notes.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == "All" || expense.category?.name == selectedCategory
            return matchesSearch && matchesCategory
        }
    }

    var body: some View {
        List {
            if !viewModel.categories.isEmpty {
                Section {
                    Picker("Category", selection: $selectedCategory) {
                        Text("All").tag("All")
                        ForEach(viewModel.categories, id: \.persistentModelID) { category in
                            Text(category.name).tag(category.name)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            Section {
                if filteredExpenses.isEmpty {
                    EmptyStateView(title: "No matching expenses", message: "Try another search or add a new expense.", symbol: "magnifyingglass")
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(filteredExpenses, id: \.persistentModelID) { expense in
                        Button { editingExpense = expense } label: {
                            ExpenseRow(expense: expense)
                                .foregroundStyle(.primary)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                viewModel.deleteExpense(expense)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            } header: {
                Text("\(filteredExpenses.count) transactions")
            }
        }
        .navigationTitle("Activity")
        .searchable(text: $searchText, prompt: "Search expenses")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAddExpense = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingAddExpense) {
            ExpenseFormView(viewModel: viewModel)
        }
        .sheet(item: $editingExpense) { expense in
            ExpenseFormView(viewModel: viewModel, expense: expense)
        }
    }
}
