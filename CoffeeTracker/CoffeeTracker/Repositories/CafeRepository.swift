import Foundation
import SwiftData

protocol CafeRepositoryProtocol {
    func fetchAll() async throws -> [Cafe]
    func fetch(id: UUID) async throws -> Cafe?
    func create(_ cafe: Cafe) async throws
    func update(_ cafe: Cafe) async throws
    func delete(_ cafe: Cafe) async throws
    func search(query: String) async throws -> [Cafe]
}

@MainActor
final class CafeRepository: CafeRepositoryProtocol {
    private let modelContainer: ModelContainer
    private var context: ModelContext {
        modelContainer.mainContext
    }

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    func fetchAll() async throws -> [Cafe] {
        let descriptor = FetchDescriptor<Cafe>(sortBy: [SortDescriptor(\.name)])
        return try context.fetch(descriptor)
    }

    func fetch(id: UUID) async throws -> Cafe? {
        let descriptor = FetchDescriptor<Cafe>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }

    func create(_ cafe: Cafe) async throws {
        context.insert(cafe)
        try context.save()
    }

    func update(_ cafe: Cafe) async throws {
        try context.save()
    }

    func delete(_ cafe: Cafe) async throws {
        context.delete(cafe)
        try context.save()
    }

    func search(query: String) async throws -> [Cafe] {
        let lowercasedQuery = query.lowercased()
        let descriptor = FetchDescriptor<Cafe>(
            predicate: #Predicate { cafe in
                cafe.name.localizedStandardContains(lowercasedQuery) ||
                (cafe.city ?? "").localizedStandardContains(lowercasedQuery) ||
                (cafe.neighborhood ?? "").localizedStandardContains(lowercasedQuery)
            },
            sortBy: [SortDescriptor(\.name)]
        )
        return try context.fetch(descriptor)
    }
}
