import Foundation
import SwiftUI

@MainActor
@Observable
final class EntryFormViewModel {
    private let entryRepository: CoffeeEntryRepositoryProtocol
    private let cafeRepository: CafeRepositoryProtocol
    private let drinkRepository: DrinkRepositoryProtocol
    private let categoryRepository: CategoryRepositoryProtocol

    var entry: CoffeeEntry?
    var date = Date()
    var selectedCafe: Cafe?
    var selectedDrink: Drink?
    var selectedCategory: EntryCategory?
    var selectedSize: DrinkSize?
    var selectedTemperature: Temperature = .hot
    var milk = ""
    var syrupOrFlavor = ""
    var rating: Int?
    var price = ""
    var notes = ""
    var tags: [String] = []
    var isFavorite = false

    var cafes: [Cafe] = []
    var drinks: [Drink] = []
    var categories: [EntryCategory] = []

    var isLoading = false
    var error: Error?

    var isValid: Bool {
        selectedCafe != nil && selectedDrink != nil && selectedCategory != nil
    }

    init(
        entryRepository: CoffeeEntryRepositoryProtocol,
        cafeRepository: CafeRepositoryProtocol,
        drinkRepository: DrinkRepositoryProtocol,
        categoryRepository: CategoryRepositoryProtocol,
        entry: CoffeeEntry? = nil,
        preselectedCafe: Cafe? = nil,
        preselectedDrink: Drink? = nil,
        preselectedCategory: EntryCategory? = nil
    ) {
        self.entryRepository = entryRepository
        self.cafeRepository = cafeRepository
        self.drinkRepository = drinkRepository
        self.categoryRepository = categoryRepository
        self.entry = entry
        self.selectedCafe = preselectedCafe
        self.selectedDrink = preselectedDrink
        self.selectedCategory = preselectedCategory

        if let entry = entry {
            populateFromEntry(entry)
        }
    }

    func loadData() async {
        do {
            cafes = try await cafeRepository.fetchAll()
            drinks = try await drinkRepository.fetchAll()
            categories = try await categoryRepository.fetchAll()
        } catch {
            self.error = error
        }
    }

    func save() async throws {
        guard let cafe = selectedCafe,
              let drink = selectedDrink,
              let category = selectedCategory else {
            throw ValidationError.missingRequiredFields
        }

        let priceDecimal: Decimal? = {
            guard !price.isEmpty, let value = Decimal(string: price) else { return nil }
            return value
        }()

        if let existingEntry = entry {
            existingEntry.date = date
            existingEntry.cafe = cafe
            existingEntry.drink = drink
            existingEntry.category = category
            existingEntry.cafeName = cafe.name
            existingEntry.drinkName = drink.name
            existingEntry.categoryName = category.name
            existingEntry.size = selectedSize
            existingEntry.temperature = selectedTemperature
            existingEntry.milk = milk.isEmpty ? nil : milk
            existingEntry.syrupOrFlavor = syrupOrFlavor.isEmpty ? nil : syrupOrFlavor
            existingEntry.rating = rating
            existingEntry.price = priceDecimal
            existingEntry.notes = notes.isEmpty ? nil : notes
            existingEntry.tags = tags
            existingEntry.isFavorite = isFavorite

            try await entryRepository.update(existingEntry)
        } else {
            let newEntry = CoffeeEntry(
                date: date,
                cafe: cafe,
                drink: drink,
                category: category,
                size: selectedSize,
                temperature: selectedTemperature,
                milk: milk.isEmpty ? nil : milk,
                syrupOrFlavor: syrupOrFlavor.isEmpty ? nil : syrupOrFlavor,
                rating: rating,
                price: priceDecimal,
                notes: notes.isEmpty ? nil : notes,
                tags: tags,
                isFavorite: isFavorite
            )

            try await entryRepository.create(newEntry)
        }
    }

    func addTag(_ tag: String) {
        let trimmed = tag.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty, !tags.contains(trimmed) else { return }
        tags.append(trimmed)
    }

    func removeTag(_ tag: String) {
        tags.removeAll { $0 == tag }
    }

    private func populateFromEntry(_ entry: CoffeeEntry) {
        date = entry.date
        selectedCafe = entry.cafe
        selectedDrink = entry.drink
        selectedCategory = entry.category
        selectedSize = entry.size
        selectedTemperature = entry.temperature
        milk = entry.milk ?? ""
        syrupOrFlavor = entry.syrupOrFlavor ?? ""
        rating = entry.rating
        price = entry.price.map { "\($0)" } ?? ""
        notes = entry.notes ?? ""
        tags = entry.tags
        isFavorite = entry.isFavorite
    }
}

enum ValidationError: LocalizedError {
    case missingRequiredFields

    var errorDescription: String? {
        switch self {
        case .missingRequiredFields:
            return "Please select a cafe, drink, and category"
        }
    }
}
