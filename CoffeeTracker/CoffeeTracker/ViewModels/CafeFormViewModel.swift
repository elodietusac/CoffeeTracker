import Foundation
import SwiftUI

@MainActor
@Observable
final class CafeFormViewModel {
    private let cafeRepository: CafeRepositoryProtocol

    var cafe: Cafe?
    var name = ""
    var address = ""
    var city = ""
    var neighborhood = ""
    var website = ""
    var defaultOrder = ""

    var isLoading = false
    var error: Error?

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    init(cafeRepository: CafeRepositoryProtocol, cafe: Cafe? = nil) {
        self.cafeRepository = cafeRepository
        self.cafe = cafe

        if let cafe = cafe {
            populateFromCafe(cafe)
        }
    }

    func save() async throws {
        guard isValid else {
            throw ValidationError.missingRequiredFields
        }

        if let existingCafe = cafe {
            existingCafe.name = name.trimmingCharacters(in: .whitespaces)
            existingCafe.address = address.isEmpty ? nil : address
            existingCafe.city = city.isEmpty ? nil : city
            existingCafe.neighborhood = neighborhood.isEmpty ? nil : neighborhood
            existingCafe.website = website.isEmpty ? nil : website
            existingCafe.defaultOrder = defaultOrder.isEmpty ? nil : defaultOrder

            try await cafeRepository.update(existingCafe)
        } else {
            let newCafe = Cafe(
                name: name.trimmingCharacters(in: .whitespaces),
                address: address.isEmpty ? nil : address,
                city: city.isEmpty ? nil : city,
                neighborhood: neighborhood.isEmpty ? nil : neighborhood,
                website: website.isEmpty ? nil : website,
                defaultOrder: defaultOrder.isEmpty ? nil : defaultOrder
            )

            try await cafeRepository.create(newCafe)
        }
    }

    private func populateFromCafe(_ cafe: Cafe) {
        name = cafe.name
        address = cafe.address ?? ""
        city = cafe.city ?? ""
        neighborhood = cafe.neighborhood ?? ""
        website = cafe.website ?? ""
        defaultOrder = cafe.defaultOrder ?? ""
    }
}
