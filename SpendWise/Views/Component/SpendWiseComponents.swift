import SwiftUI

struct SummaryCard: View {
    let title: String
    let amount: Double
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)
                .frame(width: 40, height: 40)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Text(SpendWiseFormatters.money(amount))
                .font(.title2.bold())
                .contentTransition(.numericText())
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20))
    }
}

struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: expense.category?.symbol ?? "tag.fill")
                .font(.headline)
                .foregroundStyle(Color(hex: expense.category?.colorHex ?? "#64748B"))
                .frame(width: 44, height: 44)
                .background(Color(hex: expense.category?.colorHex ?? "#64748B").opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.title).font(.headline)
                Text(expense.category?.name ?? "Uncategorized")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("−\(SpendWiseFormatters.money(expense.amount))")
                    .font(.subheadline.weight(.semibold))
                Text(expense.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 5)
    }
}

struct EmptyStateView: View {
    let title: String
    let message: String
    let symbol: String

    var body: some View {
        ContentUnavailableView(title, systemImage: symbol, description: Text(message))
            .padding(.vertical, 24)
    }
}
