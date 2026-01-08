import Foundation
import SwiftData

protocol CategoryRepositoryProtocol {
    func fetchAll() async throws -> [EntryCategory]
    func fetch(id: UUID) async throws -> EntryCategory?
    func create(_ category: EntryCategory) async throws
    func update(_ category: EntryCategory) async throws
    func delete(_ category: EntryCategory) async throws
    func reorder(_ categories: [EntryCategory]) async throws
}

@MainActor
final class CategoryRepository: CategoryRepositoryProtocol {
    private let modelContainer: ModelContainer
    private var context: ModelContext {
        modelContainer.mainContext
    }

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
    }

    func fetchAll() async throws -> [EntryCategory] {
        let descriptor = FetchDescriptor<EntryCategory>(sortBy: [SortDescriptor(\.sortOrder)])
        return try context.fetch(descriptor)
    }

    func fetch(id: UUID) async throws -> EntryCategory? {
        let descriptor = FetchDescriptor<EntryCategory>(predicate: #Predicate { $0.id == id })
        return try context.fetch(descriptor).first
    }

    func create(_ category: EntryCategory) async throws {
        context.insert(category)
        try context.save()
    }

    func update(_ category: EntryCategory) async throws {
        try context.save()
    }

    func delete(_ category: EntryCategory) async throws {
        context.delete(category)
        try context.save()
    }

    func reorder(_ categories: [EntryCategory]) async throws {
        for (index, category) in categories.enumerated() {
            category.sortOrder = index
        }
        try context.save()
    }
}
