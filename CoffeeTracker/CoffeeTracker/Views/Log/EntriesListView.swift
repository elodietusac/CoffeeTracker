import SwiftUI
import SwiftData

struct EntriesListView: View {
    @State private var viewModel: EntriesListViewModel
    @State private var showingAddEntry = false
    @State private var showingFilters = false
    @State private var selectedEntry: CoffeeEntry?

    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        let entryRepository = CoffeeEntryRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: EntriesListViewModel(entryRepository: entryRepository))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let stats = viewModel.monthlyStats {
                    ScrollView {
                        VStack(spacing: 16) {
                            InsightsHeader(stats: stats)
                                .padding(.horizontal)

                            entriesList
                        }
                    }
                } else {
                    entriesList
                }
            }
            .navigationTitle("Coffee Log")
            .searchable(text: $viewModel.searchQuery, prompt: "Search entries")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddEntry = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add entry")
                }

                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Button {
                            showingFilters = true
                        } label: {
                            Label("Filters", systemImage: "line.3.horizontal.decrease.circle")
                        }

                        if viewModel.hasActiveFilters {
                            Button(role: .destructive) {
                                viewModel.clearFilters()
                                Task {
                                    await viewModel.loadEntries()
                                }
                            } label: {
                                Label("Clear Filters", systemImage: "xmark.circle")
                            }
                        }

                        Menu("Sort") {
                            Button("Newest") {
                                viewModel.sortOrder = .newest
                                Task { await viewModel.loadEntries() }
                            }
                            Button("Highest Rated") {
                                viewModel.sortOrder = .highestRated
                                Task { await viewModel.loadEntries() }
                            }
                            Button("Price") {
                                viewModel.sortOrder = .price
                                Task { await viewModel.loadEntries() }
                            }
                        }
                    } label: {
                        Image(systemName: viewModel.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                    }
                    .accessibilityLabel("Filters and sort")
                }
            }
            .sheet(isPresented: $showingAddEntry) {
                EntryFormView(modelContainer: modelContainer)
            }
            .sheet(isPresented: $showingFilters) {
                FiltersView(filters: $viewModel.filters, modelContainer: modelContainer)
            }
            .sheet(item: $selectedEntry) { entry in
                EntryDetailView(entry: entry, modelContainer: modelContainer)
            }
            .task {
                await viewModel.loadEntries()
            }
            .onChange(of: viewModel.searchQuery) {
                Task {
                    await viewModel.loadEntries()
                }
            }
        }
    }

    private var entriesList: some View {
        List {
            if viewModel.entries.isEmpty {
                ContentUnavailableView(
                    "No Entries",
                    systemImage: "cup.and.saucer",
                    description: Text("Tap + to log your first coffee")
                )
            } else {
                ForEach(groupedEntries, id: \.0) { date, entries in
                    Section {
                        ForEach(entries) { entry in
                            EntryRow(entry: entry)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedEntry = entry
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        Task {
                                            await viewModel.deleteEntry(entry)
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }

                                    Button {
                                        Task {
                                            await viewModel.toggleFavorite(entry)
                                        }
                                    } label: {
                                        Label(
                                            entry.isFavorite ? "Unfavorite" : "Favorite",
                                            systemImage: entry.isFavorite ? "heart.slash" : "heart"
                                        )
                                    }
                                    .tint(.pink)
                                }
                        }
                    } header: {
                        Text(date, style: .date)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var groupedEntries: [(Date, [CoffeeEntry])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: viewModel.entries) { entry in
            calendar.startOfDay(for: entry.date)
        }
        return grouped.sorted { $0.key > $1.key }
    }
}

struct EntryRow: View {
    let entry: CoffeeEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.cafeName)
                        .font(.headline)

                    Text(entry.drinkName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(entry.date, style: .time)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    if entry.isFavorite {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.pink)
                            .font(.caption)
                            .accessibilityLabel("Favorite")
                    }
                }
            }

            HStack(spacing: 8) {
                CategoryPill(category: entry.category ?? EntryCategory(name: entry.categoryName, colorHex: "#007AFF"), compact: true)

                if let rating = entry.rating {
                    StarRatingDisplay(rating: rating)
                }

                if let price = entry.price {
                    Text(formatCurrency(price))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            if !entry.tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(entry.tags, id: \.self) { tag in
                            Text("#\(tag)")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0"
    }
}
