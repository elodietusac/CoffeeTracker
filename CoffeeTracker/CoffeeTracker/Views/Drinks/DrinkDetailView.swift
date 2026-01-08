import SwiftUI
import SwiftData

struct DrinkDetailView: View {
    let drink: Drink
    @Environment(\.dismiss) private var dismiss
    @State private var showingEdit = false
    @State private var showingDeleteAlert = false
    @State private var showingAddEntry = false
    @State private var stats: DrinkStats?

    private let modelContainer: ModelContainer

    init(drink: Drink, modelContainer: ModelContainer) {
        self.drink = drink
        self.modelContainer = modelContainer
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Information") {
                    DetailRow(label: "Name", value: drink.name)
                    DetailRow(label: "Category", value: drink.category.rawValue)

                    if let milk = drink.defaultMilk {
                        DetailRow(label: "Default Milk", value: milk)
                    }

                    if let size = drink.defaultSize {
                        DetailRow(label: "Default Size", value: size.rawValue)
                    }
                }

                if let stats = stats {
                    Section("Statistics") {
                        DetailRow(label: "Times Ordered", value: "\(stats.timesOrdered)")

                        if stats.averageRating > 0 {
                            DetailRow(label: "Average Rating", value: String(format: "%.1f stars", stats.averageRating))
                        }

                        if let mostCommonCafe = stats.mostCommonCafe {
                            DetailRow(label: "Most Common Cafe", value: mostCommonCafe)
                        }

                        if let mostCommonCategory = stats.mostCommonCategory {
                            DetailRow(label: "Most Common Category", value: mostCommonCategory)
                        }
                    }
                }

                Section {
                    Button {
                        showingAddEntry = true
                    } label: {
                        Label("Log This Drink", systemImage: "plus.circle.fill")
                    }
                }
            }
            .navigationTitle("Drink Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showingEdit = true
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }

                        Button(role: .destructive) {
                            showingDeleteAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingEdit) {
                DrinkFormView(drink: drink, modelContainer: modelContainer)
            }
            .sheet(isPresented: $showingAddEntry) {
                EntryFormView(preselectedDrink: drink, modelContainer: modelContainer)
            }
            .alert("Delete Drink", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    Task {
                        await deleteDrink()
                    }
                }
            } message: {
                Text("Are you sure you want to delete this drink? This action cannot be undone.")
            }
            .task {
                await loadStats()
            }
        }
    }

    private func deleteDrink() async {
        let repository = DrinkRepository(modelContainer: modelContainer)
        try? await repository.delete(drink)
        dismiss()
    }

    private func loadStats() async {
        let entries = drink.entries ?? []
        let timesOrdered = entries.count

        let ratings = entries.compactMap { $0.rating }
        let averageRating = ratings.isEmpty ? 0.0 : Double(ratings.reduce(0, +)) / Double(ratings.count)

        let cafeGroups = Dictionary(grouping: entries) { $0.cafeName }
        let mostCommonCafe = cafeGroups.max { $0.value.count < $1.value.count }?.key

        let categoryGroups = Dictionary(grouping: entries) { $0.categoryName }
        let mostCommonCategory = categoryGroups.max { $0.value.count < $1.value.count }?.key

        stats = DrinkStats(
            timesOrdered: timesOrdered,
            averageRating: averageRating,
            mostCommonCafe: mostCommonCafe,
            mostCommonCategory: mostCommonCategory
        )
    }
}

struct DrinkStats {
    let timesOrdered: Int
    let averageRating: Double
    let mostCommonCafe: String?
    let mostCommonCategory: String?
}
