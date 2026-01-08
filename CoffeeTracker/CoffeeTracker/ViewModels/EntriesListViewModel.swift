import Foundation
import SwiftUI

@MainActor
@Observable
final class EntriesListViewModel {
    private let entryRepository: CoffeeEntryRepositoryProtocol

    var entries: [CoffeeEntry] = []
    var searchQuery = ""
    var filters = EntryFilters()
    var sortOrder: EntrySortOrder = .newest
    var isLoading = false
    var error: Error?
    var monthlyStats: MonthlyStats?

    init(entryRepository: CoffeeEntryRepositoryProtocol) {
        self.entryRepository = entryRepository
    }

    func loadEntries() async {
        isLoading = true
        error = nil

        do {
            entries = try await entryRepository.search(
                query: searchQuery,
                filters: filters,
                sortOrder: sortOrder
            )
            monthlyStats = try await entryRepository.fetchMonthlyStats(month: Date())
        } catch {
            self.error = error
        }

        isLoading = false
    }

    func deleteEntry(_ entry: CoffeeEntry) async {
        do {
            try await entryRepository.delete(entry)
            await loadEntries()
        } catch {
            self.error = error
        }
    }

    func toggleFavorite(_ entry: CoffeeEntry) async {
        entry.isFavorite.toggle()
        do {
            try await entryRepository.update(entry)
            await loadEntries()
        } catch {
            self.error = error
        }
    }

    func clearFilters() {
        filters = EntryFilters()
        searchQuery = ""
    }

    var hasActiveFilters: Bool {
        filters.startDate != nil ||
        filters.endDate != nil ||
        filters.cafe != nil ||
        filters.drink != nil ||
        filters.category != nil ||
        filters.minRating != nil ||
        filters.favoritesOnly ||
        !filters.tags.isEmpty
    }
}
