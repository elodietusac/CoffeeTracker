import Foundation
import SwiftUI

@MainActor
@Observable
final class CategoriesListViewModel {
    private let categoryRepository: CategoryRepositoryProtocol

    var categories: [EntryCategory] = []
    var isLoading = false
    var error: Error?

    init(categoryRepository: CategoryRepositoryProtocol) {
        self.categoryRepository = categoryRepository
    }

    func loadCategories() async {
        isLoading = true
        error = nil

        do {
            categories = try await categoryRepository.fetchAll()
        } catch {
            self.error = error
        }

        isLoading = false
    }

    func deleteCategory(_ category: EntryCategory) async {
        do {
            try await categoryRepository.delete(category)
            await loadCategories()
        } catch {
            self.error = error
        }
    }

    func moveCategory(from source: IndexSet, to destination: Int) async {
        var reordered = categories
        reordered.move(fromOffsets: source, toOffset: destination)

        do {
            try await categoryRepository.reorder(reordered)
            await loadCategories()
        } catch {
            self.error = error
        }
    }
}
