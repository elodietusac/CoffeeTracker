import Foundation
import SwiftData

enum DrinkType: String, Codable, CaseIterable {
    case espresso = "Espresso"
    case pourOver = "Pour-over"
    case coldBrew = "Cold Brew"
    case other = "Other"
}

enum DrinkSize: String, Codable, CaseIterable {
    case small = "Small"
    case medium = "Medium"
    case large = "Large"
}

@Model
final class Drink {
    var id: UUID
    var name: String
    var categoryRaw: String
    var defaultMilk: String?
    var defaultSizeRaw: String?
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \CoffeeEntry.drink)
    var entries: [CoffeeEntry]?

    var category: DrinkType {
        get { DrinkType(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var defaultSize: DrinkSize? {
        get {
            guard let raw = defaultSizeRaw else { return nil }
            return DrinkSize(rawValue: raw)
        }
        set { defaultSizeRaw = newValue?.rawValue }
    }

    init(
        id: UUID = UUID(),
        name: String,
        category: DrinkType = .other,
        defaultMilk: String? = nil,
        defaultSize: DrinkSize? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.categoryRaw = category.rawValue
        self.defaultMilk = defaultMilk
        self.defaultSizeRaw = defaultSize?.rawValue
        self.createdAt = createdAt
    }
}
