import Foundation
import SwiftData

enum Temperature: String, Codable, CaseIterable {
    case hot = "Hot"
    case iced = "Iced"
}

@Model
final class CoffeeEntry {
    var id: UUID
    var date: Date

    // Relationships
    var cafe: Cafe?
    var drink: Drink?
    var category: EntryCategory?

    // Snapshots for history preservation
    var cafeName: String
    var drinkName: String
    var categoryName: String

    // Details
    var sizeRaw: String?
    var temperatureRaw: String
    var milk: String?
    var syrupOrFlavor: String?
    var rating: Int?
    var price: Decimal?
    var notes: String?
    var tags: [String]
    var isFavorite: Bool

    var size: DrinkSize? {
        get {
            guard let raw = sizeRaw else { return nil }
            return DrinkSize(rawValue: raw)
        }
        set { sizeRaw = newValue?.rawValue }
    }

    var temperature: Temperature {
        get { Temperature(rawValue: temperatureRaw) ?? .hot }
        set { temperatureRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        cafe: Cafe,
        drink: Drink,
        category: EntryCategory,
        size: DrinkSize? = nil,
        temperature: Temperature = .hot,
        milk: String? = nil,
        syrupOrFlavor: String? = nil,
        rating: Int? = nil,
        price: Decimal? = nil,
        notes: String? = nil,
        tags: [String] = [],
        isFavorite: Bool = false
    ) {
        self.id = id
        self.date = date
        self.cafe = cafe
        self.drink = drink
        self.category = category
        self.cafeName = cafe.name
        self.drinkName = drink.name
        self.categoryName = category.name
        self.sizeRaw = size?.rawValue
        self.temperatureRaw = temperature.rawValue
        self.milk = milk
        self.syrupOrFlavor = syrupOrFlavor
        self.rating = rating
        self.price = price
        self.notes = notes
        self.tags = tags
        self.isFavorite = isFavorite
    }
}
