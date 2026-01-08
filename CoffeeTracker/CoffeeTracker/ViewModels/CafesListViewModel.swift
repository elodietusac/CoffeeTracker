import Foundation
import SwiftUI

@MainActor
@Observable
final class CafesListViewModel {
    private let cafeRepository: CafeRepositoryProtocol

    var cafes: [Cafe] = []
    var searchQuery = ""
    var isLoading = false
    var error: Error?

    init(cafeRepository: CafeRepositoryProtocol) {
        self.cafeRepository = cafeRepository
    }

    func loadCafes() async {
        isLoading = true
        error = nil

        do {
            if searchQuery.isEmpty {
                cafes = try await cafeRepository.fetchAll()
            } else {
                cafes = try await cafeRepository.search(query: searchQuery)
            }
        } catch {
            self.error = error
        }

        isLoading = false
    }

    func deleteCafe(_ cafe: Cafe) async {
        do {
            try await cafeRepository.delete(cafe)
            await loadCafes()
        } catch {
            self.error = error
        }
    }
}
