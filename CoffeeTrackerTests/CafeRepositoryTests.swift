import XCTest
import SwiftData
@testable import CoffeeTracker

@MainActor
final class CafeRepositoryTests: XCTestCase {
    var modelContainer: ModelContainer!
    var repository: CafeRepository!

    override func setUp() async throws {
        modelContainer = try ModelContainer(
            for: Cafe.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        repository = CafeRepository(modelContainer: modelContainer)
    }

    override func tearDown() {
        modelContainer = nil
        repository = nil
    }

    func testCreateCafe() async throws {
        let cafe = Cafe(name: "Test Cafe", city: "San Francisco")

        try await repository.create(cafe)

        let cafes = try await repository.fetchAll()
        XCTAssertEqual(cafes.count, 1)
        XCTAssertEqual(cafes.first?.name, "Test Cafe")
    }

    func testFetchAllCafes() async throws {
        let cafe1 = Cafe(name: "Cafe A", city: "City A")
        let cafe2 = Cafe(name: "Cafe B", city: "City B")

        try await repository.create(cafe1)
        try await repository.create(cafe2)

        let cafes = try await repository.fetchAll()
        XCTAssertEqual(cafes.count, 2)
    }

    func testSearchCafes() async throws {
        let cafe1 = Cafe(name: "Blue Bottle", city: "San Francisco")
        let cafe2 = Cafe(name: "Sightglass", city: "San Francisco")

        try await repository.create(cafe1)
        try await repository.create(cafe2)

        let results = try await repository.search(query: "Blue")
        XCTAssertEqual(results.count, 1)
        XCTAssertEqual(results.first?.name, "Blue Bottle")
    }

    func testDeleteCafe() async throws {
        let cafe = Cafe(name: "Test Cafe")

        try await repository.create(cafe)
        var cafes = try await repository.fetchAll()
        XCTAssertEqual(cafes.count, 1)

        try await repository.delete(cafe)
        cafes = try await repository.fetchAll()
        XCTAssertEqual(cafes.count, 0)
    }
}
