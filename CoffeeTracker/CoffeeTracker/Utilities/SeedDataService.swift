import Foundation
import SwiftData

@MainActor
final class SeedDataService {
    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    func seedIfNeeded() async throws {
        let context = modelContainer.mainContext

        let cafeDescriptor = FetchDescriptor<Cafe>()
        let existingCafes = try context.fetch(cafeDescriptor)

        if !existingCafes.isEmpty {
            return
        }

        let categories = [
            EntryCategory(
                name: "Workday",
                colorHex: "#007AFF",
                iconName: "laptopcomputer",
                sortOrder: 0
            ),
            EntryCategory(
                name: "Weekend Treat",
                colorHex: "#FF9500",
                iconName: "star.fill",
                sortOrder: 1
            ),
            EntryCategory(
                name: "New Cafe",
                colorHex: "#34C759",
                iconName: "mappin.and.ellipse",
                sortOrder: 2
            ),
            EntryCategory(
                name: "To-go",
                colorHex: "#5AC8FA",
                iconName: "takeoutbag.and.cup.and.straw.fill",
                sortOrder: 3
            ),
            EntryCategory(
                name: "Study Session",
                colorHex: "#AF52DE",
                iconName: "book.fill",
                sortOrder: 4
            ),
            EntryCategory(
                name: "Social",
                colorHex: "#FF2D55",
                iconName: "person.2.fill",
                sortOrder: 5
            )
        ]

        for category in categories {
            context.insert(category)
        }

        let cafes = [
            Cafe(
                name: "Blue Bottle Coffee",
                address: "123 Main St",
                city: "San Francisco",
                neighborhood: "Mission",
                latitude: 37.7749,
                longitude: -122.4194
            ),
            Cafe(
                name: "Sightglass Coffee",
                address: "456 Valencia St",
                city: "San Francisco",
                neighborhood: "Mission"
            ),
            Cafe(
                name: "Ritual Coffee Roasters",
                address: "789 Hayes St",
                city: "San Francisco",
                neighborhood: "Hayes Valley",
                defaultOrder: "Cappuccino with oat milk"
            ),
            Cafe(
                name: "Philz Coffee",
                address: "321 Market St",
                city: "San Francisco",
                neighborhood: "Downtown"
            )
        ]

        for cafe in cafes {
            context.insert(cafe)
        }

        let drinks = [
            Drink(
                name: "Latte",
                category: .espresso,
                defaultMilk: "Whole",
                defaultSize: .medium
            ),
            Drink(
                name: "Cappuccino",
                category: .espresso,
                defaultMilk: "Whole",
                defaultSize: .small
            ),
            Drink(
                name: "Americano",
                category: .espresso,
                defaultSize: .medium
            ),
            Drink(
                name: "Espresso",
                category: .espresso,
                defaultSize: .small
            ),
            Drink(
                name: "Cold Brew",
                category: .coldBrew,
                defaultSize: .medium
            ),
            Drink(
                name: "Pour Over",
                category: .pourOver,
                defaultSize: .medium
            ),
            Drink(
                name: "Cortado",
                category: .espresso,
                defaultMilk: "Whole",
                defaultSize: .small
            ),
            Drink(
                name: "Flat White",
                category: .espresso,
                defaultMilk: "Whole",
                defaultSize: .small
            )
        ]

        for drink in drinks {
            context.insert(drink)
        }

        try context.save()

        let workdayCategory = categories[0]
        let weekendCategory = categories[1]
        let newCafeCategory = categories[2]

        let sampleEntries = [
            CoffeeEntry(
                date: Date().addingTimeInterval(-86400 * 7),
                cafe: cafes[0],
                drink: drinks[0],
                category: workdayCategory,
                size: .medium,
                temperature: .hot,
                milk: "Oat",
                rating: 5,
                price: Decimal(5.25),
                notes: "Perfect foam, great texture",
                tags: ["morning", "favorite"],
                isFavorite: true
            ),
            CoffeeEntry(
                date: Date().addingTimeInterval(-86400 * 5),
                cafe: cafes[1],
                drink: drinks[4],
                category: workdayCategory,
                size: .large,
                temperature: .iced,
                rating: 4,
                price: Decimal(4.75),
                notes: "Smooth and refreshing"
            ),
            CoffeeEntry(
                date: Date().addingTimeInterval(-86400 * 3),
                cafe: cafes[2],
                drink: drinks[1],
                category: weekendCategory,
                size: .small,
                temperature: .hot,
                milk: "Oat",
                rating: 5,
                price: Decimal(4.50),
                notes: "Best cappuccino in the city!",
                tags: ["weekend", "favorite"],
                isFavorite: true
            ),
            CoffeeEntry(
                date: Date().addingTimeInterval(-86400),
                cafe: cafes[3],
                drink: drinks[0],
                category: newCafeCategory,
                size: .medium,
                temperature: .hot,
                milk: "Whole",
                rating: 3,
                price: Decimal(5.00),
                notes: "Decent, but not amazing"
            )
        ]

        for entry in sampleEntries {
            context.insert(entry)
        }

        try context.save()
    }
}
