import Foundation
import SwiftData

@MainActor
protocol ExpenseRepository {
    func fetchExpenses() throws -> [Expense]
    func fetchCategories() throws -> [Category]
    func save() throws
    func delete(_ expense: Expense)
    func delete(_ category: Category)
}

@MainActor
final class SwiftDataExpenseRepository: ExpenseRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchExpenses() throws -> [Expense] {
        let descriptor = FetchDescriptor<Expense>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return try context.fetch(descriptor)
    }

    func fetchCategories() throws -> [Category] {
        let descriptor = FetchDescriptor<Category>(sortBy: [SortDescriptor(\.name)])
        return try context.fetch(descriptor)
    }

    func insert(_ expense: Expense) { context.insert(expense) }
    func insert(_ category: Category) { context.insert(category) }

    func save() throws {
        try context.save()
    }

    func delete(_ expense: Expense) {
        context.delete(expense)
    }

    func delete(_ category: Category) {
        context.delete(category)
    }
}
