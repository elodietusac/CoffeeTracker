import SwiftUI
import SwiftData

@main
struct CoffeeTrackerApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            let container = try ModelContainer(
                for: CoffeeEntry.self, Cafe.self, Drink.self, EntryCategory.self,
                configurations: ModelConfiguration(isStoredInMemoryOnly: false)
            )
            modelContainer = container

            Task { @MainActor in
                let seedService = SeedDataService(modelContainer: container)
                try? await seedService.seedIfNeeded()
            }
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainTabView(modelContainer: modelContainer)
        }
    }
}
