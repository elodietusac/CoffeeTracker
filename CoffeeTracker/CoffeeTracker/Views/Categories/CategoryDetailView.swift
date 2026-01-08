import SwiftUI
import SwiftData

struct CategoryDetailView: View {
    let category: EntryCategory
    @Environment(\.dismiss) private var dismiss
    @State private var showingEdit = false
    @State private var showingDeleteAlert = false
    @State private var showingAddEntry = false
    @State private var stats: CategoryStats?

    private let modelContainer: ModelContainer

    init(category: EntryCategory, modelContainer: ModelContainer) {
        self.category = category
        self.modelContainer = modelContainer
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Information") {
                    DetailRow(label: "Name", value: category.name)

                    HStack {
                        Text("Color")
                            .foregroundColor(.secondary)
                        Spacer()
                        Circle()
                            .fill(Color(hex: category.colorHex))
                            .frame(width: 24, height: 24)
                            .overlay(
                                Circle()
                                    .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                            )
                    }

                    if let iconName = category.iconName {
                        HStack {
                            Text("Icon")
                                .foregroundColor(.secondary)
                            Spacer()
                            Image(systemName: iconName)
                                .font(.title3)
                                .foregroundColor(Color(hex: category.colorHex))
                        }
                    }
                }

                if let stats = stats {
                    Section("Statistics") {
                        DetailRow(label: "Total Entries", value: "\(stats.totalEntries)")

                        if stats.averageRating > 0 {
                            DetailRow(label: "Average Rating", value: String(format: "%.1f stars", stats.averageRating))
                        }

                        if let lastUsed = stats.lastUsed {
                            DetailRow(label: "Last Used", value: lastUsed.formatted(date: .abbreviated, time: .omitted))
                        }
                    }
                }

                Section {
                    Button {
                        showingAddEntry = true
                    } label: {
                        Label("Log with This Category", systemImage: "plus.circle.fill")
                    }
                }
            }
            .navigationTitle("Category Details")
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
                CategoryFormView(category: category, modelContainer: modelContainer)
            }
            .sheet(isPresented: $showingAddEntry) {
                EntryFormView(preselectedCategory: category, modelContainer: modelContainer)
            }
            .alert("Delete Category", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    Task {
                        await deleteCategory()
                    }
                }
            } message: {
                Text("Are you sure you want to delete this category? This action cannot be undone.")
            }
            .task {
                await loadStats()
            }
        }
    }

    private func deleteCategory() async {
        let repository = CategoryRepository(modelContainer: modelContainer)
        try? await repository.delete(category)
        dismiss()
    }

    private func loadStats() async {
        let entries = category.entries ?? []
        let totalEntries = entries.count

        let ratings = entries.compactMap { $0.rating }
        let averageRating = ratings.isEmpty ? 0.0 : Double(ratings.reduce(0, +)) / Double(ratings.count)

        let lastUsed = entries.max { $0.date < $1.date }?.date

        stats = CategoryStats(
            totalEntries: totalEntries,
            averageRating: averageRating,
            lastUsed: lastUsed
        )
    }
}

struct CategoryStats {
    let totalEntries: Int
    let averageRating: Double
    let lastUsed: Date?
}
