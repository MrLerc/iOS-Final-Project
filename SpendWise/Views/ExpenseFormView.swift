import SwiftUI
import SwiftData

struct ExpenseFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var viewModel: SpendWiseViewModel
    var expense: Expense?

    @State private var title = ""
    @State private var amount = ""
    @State private var date = Date.now
    @State private var notes = ""
    @State private var paymentMethod = "Card"
    @State private var selectedCategoryID: PersistentIdentifier?
    @State private var showValidation = false
    @State private var showingNewCategory = false

    private let paymentMethods = ["Card", "Cash", "Debit", "Digital wallet", "Other"]

    init(viewModel: SpendWiseViewModel, expense: Expense? = nil) {
        self.viewModel = viewModel
        self.expense = expense
        _title = State(initialValue: expense?.title ?? "")
        _amount = State(initialValue: expense.map { String(format: "%.2f", $0.amount) } ?? "")
        _date = State(initialValue: expense?.date ?? .now)
        _notes = State(initialValue: expense?.notes ?? "")
        _paymentMethod = State(initialValue: expense?.paymentMethod ?? "Card")
        _selectedCategoryID = State(initialValue: expense?.category?.persistentModelID)
    }

    private var selectedCategory: Category? {
        viewModel.categories.first { $0.persistentModelID == selectedCategoryID }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Expense details") {
                    TextField("What did you spend on?", text: $title)
                    HStack {
                        Text("$")
                        TextField("0.00", text: $amount)
                            .keyboardType(.decimalPad)
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    Picker("Category", selection: $selectedCategoryID) {
                        Text("Uncategorized").tag(PersistentIdentifier?.none)
                        ForEach(viewModel.categories, id: \.persistentModelID) { category in
                            Text(category.name).tag(Optional(category.persistentModelID))
                        }
                    }
                    Button {
                        showingNewCategory = true
                    } label: {
                        Label("Create a category", systemImage: "plus.circle")
                    }
                    Picker("Payment method", selection: $paymentMethod) {
                        ForEach(paymentMethods, id: \.self) { Text($0) }
                    }
                }
                Section("Notes (optional)") {
                    TextField("Add a note", text: $notes, axis: .vertical)
                        .lineLimit(3...5)
                }
                if showValidation {
                    Section {
                        Label("Enter a description and a valid amount greater than zero.", systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(expense == nil ? "New Expense" : "Edit Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showingNewCategory) {
                QuickCategoryForm { name, symbol, color in
                    if let category = viewModel.addCategory(name: name, symbol: symbol, colorHex: color) {
                        selectedCategoryID = category.persistentModelID
                    }
                }
            }
        }
    }

    private func save() {
        let normalized = amount.replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value > 0, !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showValidation = true
            return
        }
        if let expense {
            viewModel.updateExpense(expense, title: title, amount: value, date: date, notes: notes, paymentMethod: paymentMethod, category: selectedCategory)
        } else {
            viewModel.addExpense(title: title, amount: value, date: date, notes: notes, paymentMethod: paymentMethod, category: selectedCategory)
        }
        dismiss()
    }
}

private struct QuickCategoryForm: View {
    @Environment(\.dismiss) private var dismiss
    let onSave: (String, String, String) -> Void
    @State private var name = ""
    @State private var symbol = "tag.fill"
    @State private var color = "#3B82F6"

    private let choices: [(String, String)] = [
        ("Slate", "#64748B"), ("Amber", "#F59E0B"), ("Blue", "#3B82F6"),
        ("Purple", "#A855F7"), ("Teal", "#14B8A6"), ("Pink", "#EC4899"),
        ("Red", "#EF4444"), ("Green", "#16A34A")
    ]
    private let symbols = ["tag.fill", "fork.knife", "car.fill", "bag.fill", "house.fill", "ticket.fill", "heart.fill", "airplane", "book.fill", "gamecontroller.fill"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Category details") {
                    TextField("Category name", text: $name)
                    Picker("Icon", selection: $symbol) {
                        ForEach(symbols, id: \.self) { icon in
                            Label(icon.replacingOccurrences(of: ".fill", with: ""), systemImage: icon).tag(icon)
                        }
                    }
                }
                Section("Choose a color") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 76))], spacing: 12) {
                        ForEach(choices, id: \.1) { choice in
                            Button {
                                color = choice.1
                            } label: {
                                VStack(spacing: 6) {
                                    Circle()
                                        .fill(Color(hex: choice.1))
                                        .frame(width: 30, height: 30)
                                        .overlay {
                                            if color == choice.1 {
                                                Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.white)
                                            }
                                        }
                                    Text(choice.0).font(.caption)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(8)
                                .background(color == choice.1 ? Color.primary.opacity(0.07) : .clear, in: RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("New Category")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        onSave(name.trimmingCharacters(in: .whitespacesAndNewlines), symbol, color)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
