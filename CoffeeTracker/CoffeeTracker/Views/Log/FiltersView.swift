import SwiftUI
import SwiftData

struct FiltersView: View {
    @Binding var filters: EntryFilters
    @Environment(\.dismiss) private var dismiss
    @State private var cafes: [Cafe] = []
    @State private var drinks: [Drink] = []
    @State private var categories: [EntryCategory] = []

    private let modelContainer: ModelContainer

    init(filters: Binding<EntryFilters>, modelContainer: ModelContainer) {
        self._filters = filters
        self.modelContainer = modelContainer
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Date Range") {
                    DatePicker("Start Date", selection: Binding(
                        get: { filters.startDate ?? Date() },
                        set: { filters.startDate = $0 }
                    ), displayedComponents: .date)
                    .disabled(filters.startDate == nil)

                    Toggle("Use Start Date", isOn: Binding(
                        get: { filters.startDate != nil },
                        set: { filters.startDate = $0 ? Date() : nil }
                    ))

                    DatePicker("End Date", selection: Binding(
                        get: { filters.endDate ?? Date() },
                        set: { filters.endDate = $0 }
                    ), displayedComponents: .date)
                    .disabled(filters.endDate == nil)

                    Toggle("Use End Date", isOn: Binding(
                        get: { filters.endDate != nil },
                        set: { filters.endDate = $0 ? Date() : nil }
                    ))
                }

                Section("Filters") {
                    Picker("Cafe", selection: $filters.cafe) {
                        Text("All Cafes").tag(nil as Cafe?)
                        ForEach(cafes, id: \.id) { cafe in
                            Text(cafe.name).tag(cafe as Cafe?)
                        }
                    }

                    Picker("Drink", selection: $filters.drink) {
                        Text("All Drinks").tag(nil as Drink?)
                        ForEach(drinks, id: \.id) { drink in
                            Text(drink.name).tag(drink as Drink?)
                        }
                    }

                    Picker("Category", selection: $filters.category) {
                        Text("All Categories").tag(nil as EntryCategory?)
                        ForEach(categories, id: \.id) { category in
                            Text(category.name).tag(category as EntryCategory?)
                        }
                    }

                    Picker("Minimum Rating", selection: $filters.minRating) {
                        Text("Any Rating").tag(nil as Int?)
                        ForEach(1...5, id: \.self) { rating in
                            Text("\(rating)+ Stars").tag(rating as Int?)
                        }
                    }

                    Toggle("Favorites Only", isOn: $filters.favoritesOnly)
                }

                Section {
                    Button("Clear All Filters") {
                        filters = EntryFilters()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .task {
                await loadData()
            }
        }
    }

    private func loadData() async {
        let cafeRepo = CafeRepository(modelContainer: modelContainer)
        let drinkRepo = DrinkRepository(modelContainer: modelContainer)
        let categoryRepo = CategoryRepository(modelContainer: modelContainer)

        cafes = (try? await cafeRepo.fetchAll()) ?? []
        drinks = (try? await drinkRepo.fetchAll()) ?? []
        categories = (try? await categoryRepo.fetchAll()) ?? []
    }
}
