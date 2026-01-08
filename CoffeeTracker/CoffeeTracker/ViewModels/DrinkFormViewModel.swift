import Foundation
import SwiftUI

@MainActor
@Observable
final class DrinkFormViewModel {
    private let drinkRepository: DrinkRepositoryProtocol

    var drink: Drink?
    var name = ""
    var category: DrinkType = .espresso
    var defaultMilk = ""
    var defaultSize: DrinkSize?

    var isLoading = false
    var error: Error?

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    init(drinkRepository: DrinkRepositoryProtocol, drink: Drink? = nil) {
        self.drinkRepository = drinkRepository
        self.drink = drink

        if let drink = drink {
            populateFromDrink(drink)
        }
    }

    func save() async throws {
        guard isValid else {
            throw ValidationError.missingRequiredFields
        }

        if let existingDrink = drink {
            existingDrink.name = name.trimmingCharacters(in: .whitespaces)
            existingDrink.category = category
            existingDrink.defaultMilk = defaultMilk.isEmpty ? nil : defaultMilk
            existingDrink.defaultSize = defaultSize

            try await drinkRepository.update(existingDrink)
        } else {
            let newDrink = Drink(
                name: name.trimmingCharacters(in: .whitespaces),
                category: category,
                defaultMilk: defaultMilk.isEmpty ? nil : defaultMilk,
                defaultSize: defaultSize
            )

            try await drinkRepository.create(newDrink)
        }
    }

    private func populateFromDrink(_ drink: Drink) {
        name = drink.name
        category = drink.category
        defaultMilk = drink.defaultMilk ?? ""
        defaultSize = drink.defaultSize
    }
}
