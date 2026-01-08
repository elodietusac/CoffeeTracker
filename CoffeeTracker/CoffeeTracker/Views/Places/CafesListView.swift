import SwiftUI
import SwiftData

struct CafesListView: View {
    @State private var viewModel: CafesListViewModel
    @State private var showingAddCafe = false
    @State private var selectedCafe: Cafe?

    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        let cafeRepository = CafeRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: CafesListViewModel(cafeRepository: cafeRepository))
    }

    var body: some View {
        NavigationStack {
            List {
                if viewModel.cafes.isEmpty {
                    ContentUnavailableView(
                        "No Cafes",
                        systemImage: "building.2",
                        description: Text("Tap + to add your first cafe")
                    )
                } else {
                    ForEach(viewModel.cafes) { cafe in
                        Button {
                            selectedCafe = cafe
                        } label: {
                            CafeRow(cafe: cafe)
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                Task {
                                    await viewModel.deleteCafe(cafe)
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Cafes")
            .searchable(text: $viewModel.searchQuery, prompt: "Search cafes")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddCafe = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add cafe")
                }
            }
            .sheet(isPresented: $showingAddCafe) {
                CafeFormView(modelContainer: modelContainer)
            }
            .sheet(item: $selectedCafe) { cafe in
                CafeDetailView(cafe: cafe, modelContainer: modelContainer)
            }
            .task {
                await viewModel.loadCafes()
            }
            .onChange(of: viewModel.searchQuery) {
                Task {
                    await viewModel.loadCafes()
                }
            }
        }
    }
}

struct CafeRow: View {
    let cafe: Cafe

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(cafe.name)
                .font(.headline)

            if let neighborhood = cafe.neighborhood, let city = cafe.city {
                Text("\(neighborhood), \(city)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else if let city = cafe.city {
                Text(city)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            if let address = cafe.address {
                Text(address)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
