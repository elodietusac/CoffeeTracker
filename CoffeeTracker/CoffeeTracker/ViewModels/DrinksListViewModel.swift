import Foundation
import SwiftUI

@MainActor
@Observable
final class DrinksListViewModel {
    private let drinkRepository: DrinkRepositoryProtocol

    var drinks: [Drink] = []
    var searchQuery = ""
    var isLoading = false
    var error: Error?

    var groupedDrinks: [(DrinkType, [Drink])] {
        let grouped = Dictionary(grouping: drinks) { $0.category }
        return DrinkType.allCases.compactMap { type in
            guard let drinksForType = grouped[type], !drinksForType.isEmpty else { return nil }
            return (type, drinksForType.sorted { $0.name < $1.name })
        }
    }

    init(drinkRepository: DrinkRepositoryProtocol) {
        self.drinkRepository = drinkRepository
    }

    func loadDrinks() async {
        isLoading = true
        error = nil

        do {
            if searchQuery.isEmpty {
                drinks = try await drinkRepository.fetchAll()
            } else {
                drinks = try await drinkRepository.search(query: searchQuery)
            }
        } catch {
            self.error = error
        }

        isLoading = false
    }

    func deleteDrink(_ drink: Drink) async {
        do {
            try await drinkRepository.delete(drink)
            await loadDrinks()
        } catch {
            self.error = error
        }
    }
}
