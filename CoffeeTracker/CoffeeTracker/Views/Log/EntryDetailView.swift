import SwiftUI
import SwiftData

struct EntryDetailView: View {
    let entry: CoffeeEntry
    @Environment(\.dismiss) private var dismiss
    @State private var showingEdit = false
    @State private var showingDeleteAlert = false

    private let modelContainer: ModelContainer

    init(entry: CoffeeEntry, modelContainer: ModelContainer) {
        self.entry = entry
        self.modelContainer = modelContainer
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    DetailRow(label: "Date", value: entry.date.formatted(date: .long, time: .shortened))
                    DetailRow(label: "Cafe", value: entry.cafeName)
                    DetailRow(label: "Drink", value: entry.drinkName)

                    HStack {
                        Text("Category")
                            .foregroundColor(.secondary)
                        Spacer()
                        if let category = entry.category {
                            CategoryPill(category: category)
                        } else {
                            Text(entry.categoryName)
                        }
                    }
                }

                Section("Details") {
                    DetailRow(label: "Temperature", value: entry.temperature.rawValue)

                    if let size = entry.size {
                        DetailRow(label: "Size", value: size.rawValue)
                    }

                    if let milk = entry.milk {
                        DetailRow(label: "Milk", value: milk)
                    }

                    if let syrup = entry.syrupOrFlavor {
                        DetailRow(label: "Syrup/Flavor", value: syrup)
                    }

                    if let price = entry.price {
                        DetailRow(label: "Price", value: formatCurrency(price))
                    }

                    if let rating = entry.rating {
                        HStack {
                            Text("Rating")
                                .foregroundColor(.secondary)
                            Spacer()
                            StarRatingDisplay(rating: rating)
                        }
                    }

                    if entry.isFavorite {
                        HStack {
                            Text("Favorite")
                                .foregroundColor(.secondary)
                            Spacer()
                            Image(systemName: "heart.fill")
                                .foregroundColor(.pink)
                        }
                    }
                }

                if !entry.tags.isEmpty {
                    Section("Tags") {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(entry.tags, id: \.self) { tag in
                                    Text("#\(tag)")
                                        .font(.subheadline)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(Color.accentColor.opacity(0.2))
                                        .foregroundColor(.accentColor)
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }
                }

                if let notes = entry.notes, !notes.isEmpty {
                    Section("Notes") {
                        Text(notes)
                            .font(.body)
                    }
                }

                Section {
                    ShareLink(
                        item: generateShareText(),
                        subject: Text("Coffee Entry")
                    ) {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                }
            }
            .navigationTitle("Entry Details")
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
                EntryFormView(entry: entry, modelContainer: modelContainer)
            }
            .alert("Delete Entry", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    Task {
                        await deleteEntry()
                    }
                }
            } message: {
                Text("Are you sure you want to delete this entry? This action cannot be undone.")
            }
        }
    }

    private func deleteEntry() async {
        let repository = CoffeeEntryRepository(modelContainer: modelContainer)
        try? await repository.delete(entry)
        dismiss()
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0"
    }

    private func generateShareText() -> String {
        var text = "Coffee Entry\n\n"
        text += "Date: \(entry.date.formatted(date: .long, time: .shortened))\n"
        text += "Cafe: \(entry.cafeName)\n"
        text += "Drink: \(entry.drinkName)\n"
        text += "Category: \(entry.categoryName)\n"

        if let rating = entry.rating {
            text += "Rating: \(String(repeating: "⭐️", count: rating))\n"
        }

        if let notes = entry.notes {
            text += "\nNotes: \(notes)\n"
        }

        return text
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
        }
    }
}
