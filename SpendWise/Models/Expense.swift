import Foundation
import SwiftData

@Model
final class Expense {
    var title: String
    var amount: Double
    var date: Date
    var notes: String
    var paymentMethod: String
    var category: Category?

    init(
        title: String,
        amount: Double,
        date: Date = .now,
        notes: String = "",
        paymentMethod: String = "Card",
        category: Category? = nil
    ) {
        self.title = title
        self.amount = amount
        self.date = date
        self.notes = notes
        self.paymentMethod = paymentMethod
        self.category = category
    }
}
