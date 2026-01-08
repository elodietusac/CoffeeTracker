import SwiftUI
import SwiftData

struct CoffeeLogView: View {
    @State private var viewModel: CoffeeLogViewModel
    @State private var showingFilters = false
    @State private var showingAddEntry = false
    @State private var selectedEntry: CoffeeEntry?
    @State private var selectedTopList: TopListType?

    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        let entryRepository = CoffeeEntryRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: CoffeeLogViewModel(entryRepository: entryRepository))
    }

    var body: some View {
        NavigationStack {
            List {
                // Time Scope Control
                Section {
                    Picker("Time Period", selection: $viewModel.selectedScope) {
                        ForEach(TimeScope.allCases, id: \.self) { scope in
                            Text(scope.rawValue).tag(scope)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    .listRowBackground(Color.clear)
                }

                // Summary Section
                if !viewModel.filteredEntries.isEmpty {
                    Section {
                        CoffeeSummaryRow(
                            metrics: viewModel.summaryMetrics,
                            scope: viewModel.selectedScope
                        )
                    }
                }

                // Recent Entries Section
                Section {
                    if viewModel.isLoading {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                        .padding()
                    } else if viewModel.filteredEntries.isEmpty {
                        if viewModel.searchText.isEmpty {
                            EmptyStateView(
                                title: "No Coffee Yet",
                                message: "Start tracking your coffee journey by adding your first entry.",
                                icon: "cup.and.saucer",
                                actionTitle: "Add Entry",
                                action: { showingAddEntry = true }
                            )
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                        } else {
                            ContentUnavailableView.search
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color.clear)
                        }
                    } else {
                        ForEach(viewModel.filteredEntries) { entry in
                            PolishedCoffeeEntryRow(entry: entry)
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
                    }
                } header: {
                    if !viewModel.filteredEntries.isEmpty {
                        Text("Recent Entries")
                    }
                }

                // Insights Section
                if !viewModel.filteredEntries.isEmpty {
                    Section("Insights") {
                        Button {
                            selectedTopList = .cafes
                        } label: {
                            InsightsRow(
                                title: "Top Cafes",
                                icon: "building.2.fill",
                                items: viewModel.topCafes
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            selectedTopList = .drinks
                        } label: {
                            InsightsRow(
                                title: "Top Drinks",
                                icon: "cup.and.saucer.fill",
                                items: viewModel.topDrinks
                            )
                        }
                        .buttonStyle(.plain)

                        Button {
                            selectedTopList = .categories
                        } label: {
                            InsightsRow(
                                title: "Top Categories",
                                icon: "tag.fill",
                                items: viewModel.topCategories
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Coffee Log")
            .searchable(text: $viewModel.searchText, prompt: "Search entries")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showingFilters = true
                    } label: {
                        Label("Filters", systemImage: "line.3.horizontal.decrease.circle")
                    }
                    .accessibilityLabel("Filters")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddEntry = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add entry")
                }
            }
            .sheet(isPresented: $showingAddEntry) {
                EntryFormView(modelContainer: modelContainer)
            }
            .sheet(isPresented: $showingFilters) {
                FiltersView(filters: .constant(EntryFilters()), modelContainer: modelContainer)
            }
            .sheet(item: $selectedEntry) { entry in
                EntryDetailView(entry: entry, modelContainer: modelContainer)
            }
            .sheet(item: $selectedTopList) { type in
                TopListDetailView(
                    type: type,
                    items: itemsForTopList(type)
                )
            }
            .task {
                await viewModel.loadEntries()
            }
            .refreshable {
                await viewModel.loadEntries()
            }
        }
    }

    private func itemsForTopList(_ type: TopListType) -> [TopItem] {
        switch type {
        case .cafes: return Array(viewModel.topCafes)
        case .drinks: return Array(viewModel.topDrinks)
        case .categories: return Array(viewModel.topCategories)
        }
    }
}

extension TopListType: Identifiable {
    var id: String { title }
}
