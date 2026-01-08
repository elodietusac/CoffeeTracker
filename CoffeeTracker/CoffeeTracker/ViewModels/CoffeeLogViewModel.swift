import Foundation
import SwiftUI

enum TimeScope: String, CaseIterable {
    case thisMonth = "This Month"
    case threeMonths = "3M"
    case year = "Year"
    case all = "All"

    var dateRange: (start: Date?, end: Date?) {
        let calendar = Calendar.current
        let now = Date()

        switch self {
        case .thisMonth:
            let start = calendar.date(from: calendar.dateComponents([.year, .month], from: now))
            return (start, nil)
        case .threeMonths:
            let start = calendar.date(byAdding: .month, value: -3, to: now)
            return (start, nil)
        case .year:
            let start = calendar.date(byAdding: .year, value: -1, to: now)
            return (start, nil)
        case .all:
            return (nil, nil)
        }
    }
}

struct SummaryMetrics {
    let count: Int
    let spend: Decimal
    let averageRating: Double
}

struct TopItem: Identifiable {
    let id = UUID()
    let name: String
    let count: Int
}

@MainActor
@Observable
final class CoffeeLogViewModel {
    private let entryRepository: CoffeeEntryRepositoryProtocol

    var entries: [CoffeeEntry] = []
    var searchText = ""
    var selectedScope: TimeScope = .thisMonth
    var isLoading = false
    var error: Error?

    var filteredEntries: [CoffeeEntry] {
        var result = entries

        // Apply scope filter
        let (startDate, _) = selectedScope.dateRange
        if let startDate = startDate {
            result = result.filter { $0.date >= startDate }
        }

        // Apply search filter
        if !searchText.isEmpty {
            let lowercased = searchText.lowercased()
            result = result.filter { entry in
                entry.cafeName.localizedStandardContains(lowercased) ||
                entry.drinkName.localizedStandardContains(lowercased) ||
                entry.categoryName.localizedStandardContains(lowercased) ||
                (entry.notes ?? "").localizedStandardContains(lowercased) ||
                entry.tags.contains { $0.localizedStandardContains(lowercased) }
            }
        }

        return result.sorted { $0.date > $1.date }
    }

    var summaryMetrics: SummaryMetrics {
        let scopedEntries = filteredEntries
        let count = scopedEntries.count
        let spend = scopedEntries.reduce(Decimal(0)) { $0 + ($1.price ?? 0) }
        let ratings = scopedEntries.compactMap { $0.rating }
        let averageRating = ratings.isEmpty ? 0.0 : Double(ratings.reduce(0, +)) / Double(ratings.count)

        return SummaryMetrics(count: count, spend: spend, averageRating: averageRating)
    }

    var topCafes: [TopItem] {
        let groups = Dictionary(grouping: filteredEntries) { $0.cafeName }
        return groups.map { TopItem(name: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count || ($0.count == $1.count && $0.name < $1.name) }
            .prefix(3)
            .map { $0 }
    }

    var topDrinks: [TopItem] {
        let groups = Dictionary(grouping: filteredEntries) { $0.drinkName }
        return groups.map { TopItem(name: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count || ($0.count == $1.count && $0.name < $1.name) }
            .prefix(3)
            .map { $0 }
    }

    var topCategories: [TopItem] {
        let groups = Dictionary(grouping: filteredEntries) { $0.categoryName }
        return groups.map { TopItem(name: $0.key, count: $0.value.count) }
            .sorted { $0.count > $1.count || ($0.count == $1.count && $0.name < $1.name) }
            .prefix(3)
            .map { $0 }
    }

    init(entryRepository: CoffeeEntryRepositoryProtocol) {
        self.entryRepository = entryRepository
    }

    func loadEntries() async {
        isLoading = true
        error = nil

        do {
            entries = try await entryRepository.fetchAll()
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
        } catch {
            self.error = error
        }
    }
}
