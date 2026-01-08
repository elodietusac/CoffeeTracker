import SwiftUI
import SwiftData

struct DrinksListView: View {
    @State private var viewModel: DrinksListViewModel
    @State private var showingAddDrink = false
    @State private var selectedDrink: Drink?

    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        let drinkRepository = DrinkRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: DrinksListViewModel(drinkRepository: drinkRepository))
    }

    var body: some View {
        NavigationStack {
            List {
                if viewModel.drinks.isEmpty {
                    ContentUnavailableView(
                        "No Drinks",
                        systemImage: "cup.and.saucer",
                        description: Text("Tap + to add your first drink")
                    )
                } else {
                    ForEach(viewModel.groupedDrinks, id: \.0) { drinkType, drinks in
                        Section(drinkType.rawValue) {
                            ForEach(drinks) { drink in
                                Button {
                                    selectedDrink = drink
                                } label: {
                                    DrinkRow(drink: drink)
                                }
                                .buttonStyle(.plain)
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        Task {
                                            await viewModel.deleteDrink(drink)
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Drinks")
            .searchable(text: $viewModel.searchQuery, prompt: "Search drinks")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddDrink = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add drink")
                }
            }
            .sheet(isPresented: $showingAddDrink) {
                DrinkFormView(modelContainer: modelContainer)
            }
            .sheet(item: $selectedDrink) { drink in
                DrinkDetailView(drink: drink, modelContainer: modelContainer)
            }
            .task {
                await viewModel.loadDrinks()
            }
            .onChange(of: viewModel.searchQuery) {
                Task {
                    await viewModel.loadDrinks()
                }
            }
        }
    }
}

struct DrinkRow: View {
    let drink: Drink

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(drink.name)
                .font(.headline)

            HStack(spacing: 8) {
                if let milk = drink.defaultMilk {
                    Text("Default: \(milk) milk")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                if let size = drink.defaultSize {
                    if drink.defaultMilk != nil {
                        Text("•")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Text(size.rawValue)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
