import Foundation
import SwiftData

@Model
final class Category {
    var name: String
    var symbol: String
    var colorHex: String
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Expense.category)
    var expenses: [Expense] = []

    init(name: String, symbol: String = "tag.fill", colorHex: String = "#64748B") {
        self.name = name
        self.symbol = symbol
        self.colorHex = colorHex
        self.createdAt = .now
    }
}
