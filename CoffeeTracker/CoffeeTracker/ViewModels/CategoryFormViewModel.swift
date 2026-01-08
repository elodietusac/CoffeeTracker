import Foundation
import SwiftUI

@MainActor
@Observable
final class CategoryFormViewModel {
    private let categoryRepository: CategoryRepositoryProtocol

    var category: EntryCategory?
    var name = ""
    var colorHex = "#007AFF"
    var iconName = ""

    var isLoading = false
    var error: Error?

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    init(categoryRepository: CategoryRepositoryProtocol, category: EntryCategory? = nil) {
        self.categoryRepository = categoryRepository
        self.category = category

        if let category = category {
            populateFromCategory(category)
        }
    }

    func save() async throws {
        guard isValid else {
            throw ValidationError.missingRequiredFields
        }

        if let existingCategory = category {
            existingCategory.name = name.trimmingCharacters(in: .whitespaces)
            existingCategory.colorHex = colorHex
            existingCategory.iconName = iconName.isEmpty ? nil : iconName

            try await categoryRepository.update(existingCategory)
        } else {
            let allCategories = try await categoryRepository.fetchAll()
            let maxSortOrder = allCategories.map { $0.sortOrder }.max() ?? -1

            let newCategory = EntryCategory(
                name: name.trimmingCharacters(in: .whitespaces),
                colorHex: colorHex,
                iconName: iconName.isEmpty ? nil : iconName,
                sortOrder: maxSortOrder + 1
            )

            try await categoryRepository.create(newCategory)
        }
    }

    private func populateFromCategory(_ category: EntryCategory) {
        name = category.name
        colorHex = category.colorHex
        iconName = category.iconName ?? ""
    }
}
