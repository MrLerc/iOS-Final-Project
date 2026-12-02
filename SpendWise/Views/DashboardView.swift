import SwiftUI

struct DashboardView: View {
    @Bindable var viewModel: SpendWiseViewModel
    @State private var showingAddExpense = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header
                HStack(spacing: 12) {
                    SummaryCard(title: "Spent this month", amount: viewModel.currentMonthTotal, symbol: "arrow.up.right", tint: Color(hex: "#2563EB"))
                    SummaryCard(title: "All-time spending", amount: viewModel.allTimeTotal, symbol: "wallet.bifold", tint: Color(hex: "#0D9488"))
                }
                HStack {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Your money, in focus")
                            .font(.headline)
                        Text("Small steps make a clearer picture.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "sparkles")
                        .font(.title2)
                        .foregroundStyle(Color(hex: "#2563EB"))
                }
                .padding(18)
                .background(Color(hex: "#2563EB").opacity(0.08), in: RoundedRectangle(cornerRadius: 20))

                HStack {
                    Text("Spending by category").font(.title3.bold())
                    Spacer()
                    NavigationLink("See reports") { ReportsView(viewModel: viewModel) }
                        .font(.subheadline.weight(.semibold))
                }
                if viewModel.currentMonthExpenses.isEmpty {
                    EmptyStateView(title: "No spending yet", message: "Add your first expense to start tracking your money.", symbol: "chart.pie")
                } else {
                    VStack(spacing: 15) {
                        ForEach(viewModel.categories, id: \.persistentModelID) { category in
                            let total = viewModel.total(for: category)
                            if total > 0 {
                                VStack(spacing: 7) {
                                    HStack {
                                        Label(category.name, systemImage: category.symbol)
                                            .font(.subheadline.weight(.medium))
                                        Spacer()
                                        Text(SpendWiseFormatters.money(total))
                                            .font(.subheadline.weight(.semibold))
                                    }
                                    GeometryReader { proxy in
                                        let ratio = viewModel.currentMonthTotal > 0 ? total / viewModel.currentMonthTotal : 0
                                        ZStack(alignment: .leading) {
                                            Capsule().fill(Color.secondary.opacity(0.12))
                                            Capsule().fill(Color(hex: category.colorHex))
                                                .frame(width: proxy.size.width * ratio)
                                        }
                                    }
                                    .frame(height: 8)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
                }

                HStack {
                    Text("Recent activity").font(.title3.bold())
                    Spacer()
                    NavigationLink("View all") { ExpenseListView(viewModel: viewModel) }
                        .font(.subheadline.weight(.semibold))
                }
                if viewModel.expenses.isEmpty {
                    EmptyStateView(title: "Nothing to show", message: "Your latest expenses will appear here.", symbol: "receipt")
                } else {
                    VStack(spacing: 10) {
                        ForEach(viewModel.expenses.prefix(5), id: \.persistentModelID) { expense in
                            ExpenseRow(expense: expense)
                            if expense.persistentModelID != viewModel.expenses.prefix(5).last?.persistentModelID {
                                Divider()
                            }
                        }
                    }
                    .padding(.horizontal, 2)
                }
            }
            .padding()
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("SpendWise")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showingAddExpense = true } label: {
                    Image(systemName: "plus")
                        .font(.headline)
                }
                .accessibilityLabel("Add expense")
            }
        }
        .sheet(isPresented: $showingAddExpense) {
            ExpenseFormView(viewModel: viewModel)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text("Good spending starts here.")
                .font(.title2.bold())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
