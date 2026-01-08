import Foundation
import SwiftData

@Model
final class EntryCategory {
    var id: UUID
    var name: String
    var colorHex: String
    var iconName: String?
    var sortOrder: Int
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \CoffeeEntry.category)
    var entries: [CoffeeEntry]?

    init(
        id: UUID = UUID(),
        name: String,
        colorHex: String,
        iconName: String? = nil,
        sortOrder: Int = 0,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.colorHex = colorHex
        self.iconName = iconName
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }
}
