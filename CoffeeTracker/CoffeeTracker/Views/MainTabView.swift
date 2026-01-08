import SwiftUI
import SwiftData

struct MainTabView: View {
    let modelContainer: ModelContainer

    var body: some View {
        TabView {
            EntriesListView(modelContainer: modelContainer)
                .tabItem {
                    Label("Log", systemImage: "cup.and.saucer.fill")
                }
                .accessibilityLabel("Coffee Log")

            CafesListView(modelContainer: modelContainer)
                .tabItem {
                    Label("Places", systemImage: "building.2.fill")
                }
                .accessibilityLabel("Cafes")

            DrinksListView(modelContainer: modelContainer)
                .tabItem {
                    Label("Drinks", systemImage: "mug.fill")
                }
                .accessibilityLabel("Drinks")

            CategoriesListView(modelContainer: modelContainer)
                .tabItem {
                    Label("Categories", systemImage: "tag.fill")
                }
                .accessibilityLabel("Categories")
        }
    }
}
