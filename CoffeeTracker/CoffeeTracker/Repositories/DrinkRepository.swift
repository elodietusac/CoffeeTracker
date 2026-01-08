import Foundation
import SwiftData

protocol DrinkRepositoryProtocol {
    func fetchAll() async throws -> [Drink]
    func fetch(id: UUID) async throws -> Drink?
    func create(_ drink: Drink) async throws
    func update(_ drink: Drink) async throws
    func delete(_ drink: Drink) async throws
    func search(query: String) async throws -> [Drink]
}

@MainActor
final class DrinkRepository: DrinkRepositoryProtocol {
    private let modelContainer: ModelContainer
    private var context: ModelContext {
        modelContainer.mainContext
    }

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    func fetchAll() async throws -> [Drink] {
        let descriptor = FetchDescriptor<Drink>(sortBy: [SortDescriptor(\.name)])
        return try context.fetch(descriptor)
    }

    func fetch(id: UUID) async throws -> Drink? {
        let descriptor = FetchDescriptor<Drink>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }

    func create(_ drink: Drink) async throws {
        context.insert(drink)
        try context.save()
    }

    func update(_ drink: Drink) async throws {
        try context.save()
    }

    func delete(_ drink: Drink) async throws {
        context.delete(drink)
        try context.save()
    }

    func search(query: String) async throws -> [Drink] {
        let lowercasedQuery = query.lowercased()
        let descriptor = FetchDescriptor<Drink>(
            predicate: #Predicate { drink in
                drink.name.localizedStandardContains(lowercasedQuery)
            },
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor)
    }
}
