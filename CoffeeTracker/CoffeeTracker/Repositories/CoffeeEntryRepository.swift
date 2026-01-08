import Foundation
import SwiftData

struct EntryFilters {
    var startDate: Date?
    var endDate: Date?
    var cafe: Cafe?
    var drink: Drink?
    var category: EntryCategory?
    var minRating: Int?
    var favoritesOnly: Bool = false
    var tags: [String] = []
}

enum EntrySortOrder {
    case newest
    case highestRated
    case price
}

protocol CoffeeEntryRepositoryProtocol {
    func fetchAll() async throws -> [CoffeeEntry]
    func fetch(id: UUID) async throws -> CoffeeEntry?
    func create(_ entry: CoffeeEntry) async throws
    func update(_ entry: CoffeeEntry) async throws
    func delete(_ entry: CoffeeEntry) async throws
    func search(query: String, filters: EntryFilters, sortOrder: EntrySortOrder) async throws -> [CoffeeEntry]
    func fetchMonthlyStats(month: Date) async throws -> MonthlyStats
}

struct MonthlyStats {
    var totalEntries: Int
    var totalSpend: Decimal
    var averageRating: Double
    var topCafes: [(name: String, count: Int)]
    var topDrinks: [(name: String, count: Int)]
    var topCategories: [(name: String, count: Int)]
}

@MainActor
final class CoffeeEntryRepository: CoffeeEntryRepositoryProtocol {
    private let modelContainer: ModelContainer
    private var context: ModelContext {
        modelContainer.mainContext
    }

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    func fetchAll() async throws -> [CoffeeEntry] {
        let descriptor = FetchDescriptor<CoffeeEntry>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        return try context.fetch(descriptor)
    }

    func fetch(id: UUID) async throws -> CoffeeEntry? {
        let descriptor = FetchDescriptor<CoffeeEntry>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }

    func create(_ entry: CoffeeEntry) async throws {
        context.insert(entry)
        try context.save()
    }

    func update(_ entry: CoffeeEntry) async throws {
        try context.save()
    }

    func delete(_ entry: CoffeeEntry) async throws {
        context.delete(entry)
        try context.save()
    }

    func search(query: String, filters: EntryFilters, sortOrder: EntrySortOrder) async throws -> [CoffeeEntry] {
        let descriptor = FetchDescriptor<CoffeeEntry>()

        let allEntries = try context.fetch(descriptor)

        var filtered = allEntries.filter { entry in
            var matches = true

            if !query.isEmpty {
                let lowercased = query.lowercased()
                matches = matches && (
                    entry.cafeName.localizedStandardContains(lowercased) ||
                    entry.drinkName.localizedStandardContains(lowercased) ||
                    entry.categoryName.localizedStandardContains(lowercased) ||
                    (entry.notes ?? "").localizedStandardContains(lowercased) ||
                    entry.tags.contains { $0.localizedStandardContains(lowercased) }
                )
            }

            if let startDate = filters.startDate {
                matches = matches && entry.date >= startDate
            }

            if let endDate = filters.endDate {
                matches = matches && entry.date <= endDate
            }

            if let cafe = filters.cafe {
                matches = matches && entry.cafe?.id == cafe.id
            }

            if let drink = filters.drink {
                matches = matches && entry.drink?.id == drink.id
            }

            if let category = filters.category {
                matches = matches && entry.category?.id == category.id
            }

            if let minRating = filters.minRating {
                matches = matches && (entry.rating ?? 0) >= minRating
            }

            if filters.favoritesOnly {
                matches = matches && entry.isFavorite
            }

            if !filters.tags.isEmpty {
                matches = matches && filters.tags.allSatisfy { tag in
                    entry.tags.contains { $0.localizedCaseInsensitiveContains(tag) }
                }
            }

            return matches
        }

        switch sortOrder {
        case .newest:
            filtered.sort { $0.date > $1.date }
        case .highestRated:
            filtered.sort { ($0.rating ?? 0) > ($1.rating ?? 0) }
        case .price:
            filtered.sort { ($0.price as NSDecimalNumber?)?.doubleValue ?? 0 > ($1.price as NSDecimalNumber?)?.doubleValue ?? 0 }
        }

        return filtered
    }

    func fetchMonthlyStats(month: Date) async throws -> MonthlyStats {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: month)
        guard let startOfMonth = calendar.date(from: components),
              let endOfMonth = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: startOfMonth) else {
            return MonthlyStats(totalEntries: 0, totalSpend: 0, averageRating: 0, topCafes: [], topDrinks: [], topCategories: [])
        }

        let descriptor = FetchDescriptor<CoffeeEntry>()
        let allEntries = try context.fetch(descriptor)

        let monthEntries = allEntries.filter { entry in
            entry.date >= startOfMonth && entry.date <= endOfMonth
        }

        let totalEntries = monthEntries.count
        let totalSpend = monthEntries.reduce(Decimal(0)) { $0 + ($1.price ?? 0) }

        let ratings = monthEntries.compactMap { $0.rating }
        let averageRating = ratings.isEmpty ? 0.0 : Double(ratings.reduce(0, +)) / Double(ratings.count)

        let cafeGroups = Dictionary(grouping: monthEntries) { $0.cafeName }
        let topCafes = cafeGroups.map { ($0.key, $0.value.count) }
            .sorted { $0.1 > $1.1 }
            .prefix(3)
            .map { $0 }

        let drinkGroups = Dictionary(grouping: monthEntries) { $0.drinkName }
        let topDrinks = drinkGroups.map { ($0.key, $0.value.count) }
            .sorted { $0.1 > $1.1 }
            .prefix(3)
            .map { $0 }

        let categoryGroups = Dictionary(grouping: monthEntries) { $0.categoryName }
        let topCategories = categoryGroups.map { ($0.key, $0.value.count) }
            .sorted { $0.1 > $1.1 }
            .prefix(3)
            .map { $0 }

        return MonthlyStats(
            totalEntries: totalEntries,
            totalSpend: totalSpend,
            averageRating: averageRating,
            topCafes: topCafes,
            topDrinks: topDrinks,
            topCategories: topCategories
        )
    }
}
