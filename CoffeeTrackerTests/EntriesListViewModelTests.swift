import XCTest
import SwiftData
@testable import CoffeeTracker

@MainActor
final class EntriesListViewModelTests: XCTestCase {
    var modelContainer: ModelContainer!
    var repository: CoffeeEntryRepository!
    var viewModel: EntriesListViewModel!

    override func setUp() async throws {
        modelContainer = try ModelContainer(
            for: CoffeeEntry.self, Cafe.self, Drink.self, EntryCategory.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        repository = CoffeeEntryRepository(modelContainer: modelContainer)
        viewModel = EntriesListViewModel(entryRepository: repository)
    }

    override func tearDown() {
        modelContainer = nil
        repository = nil
        viewModel = nil
    }

    func testLoadEntries() async throws {
        let cafe = Cafe(name: "Test Cafe")
        let drink = Drink(name: "Latte")
        let category = EntryCategory(name: "Workday", colorHex: "#007AFF")

        modelContainer.mainContext.insert(cafe)
        modelContainer.mainContext.insert(drink)
        modelContainer.mainContext.insert(category)

        let entry = CoffeeEntry(
            cafe: cafe,
            drink: drink,
            category: category,
            rating: 5
        )

        try await repository.create(entry)

        await viewModel.loadEntries()

        XCTAssertEqual(viewModel.entries.count, 1)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.error)
    }

    func testSearchEntries() async throws {
        let cafe1 = Cafe(name: "Blue Bottle")
        let cafe2 = Cafe(name: "Sightglass")
        let drink = Drink(name: "Latte")
        let category = EntryCategory(name: "Workday", colorHex: "#007AFF")

        modelContainer.mainContext.insert(cafe1)
        modelContainer.mainContext.insert(cafe2)
        modelContainer.mainContext.insert(drink)
        modelContainer.mainContext.insert(category)

        let entry1 = CoffeeEntry(cafe: cafe1, drink: drink, category: category)
        let entry2 = CoffeeEntry(cafe: cafe2, drink: drink, category: category)

        try await repository.create(entry1)
        try await repository.create(entry2)

        viewModel.searchQuery = "Blue"
        await viewModel.loadEntries()

        XCTAssertEqual(viewModel.entries.count, 1)
        XCTAssertEqual(viewModel.entries.first?.cafeName, "Blue Bottle")
    }

    func testFilterByFavorites() async throws {
        let cafe = Cafe(name: "Test Cafe")
        let drink = Drink(name: "Latte")
        let category = EntryCategory(name: "Workday", colorHex: "#007AFF")

        modelContainer.mainContext.insert(cafe)
        modelContainer.mainContext.insert(drink)
        modelContainer.mainContext.insert(category)

        let entry1 = CoffeeEntry(cafe: cafe, drink: drink, category: category, isFavorite: true)
        let entry2 = CoffeeEntry(cafe: cafe, drink: drink, category: category, isFavorite: false)

        try await repository.create(entry1)
        try await repository.create(entry2)

        viewModel.filters.favoritesOnly = true
        await viewModel.loadEntries()

        XCTAssertEqual(viewModel.entries.count, 1)
        XCTAssertTrue(viewModel.entries.first?.isFavorite ?? false)
    }

    func testClearFilters() {
        viewModel.filters.favoritesOnly = true
        viewModel.filters.minRating = 4
        viewModel.searchQuery = "test"

        viewModel.clearFilters()

        XCTAssertFalse(viewModel.filters.favoritesOnly)
        XCTAssertNil(viewModel.filters.minRating)
        XCTAssertEqual(viewModel.searchQuery, "")
    }
}
