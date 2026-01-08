import SwiftUI
import SwiftData
import MapKit

struct CafeDetailView: View {
    let cafe: Cafe
    @Environment(\.dismiss) private var dismiss
    @State private var showingEdit = false
    @State private var showingDeleteAlert = false
    @State private var showingAddEntry = false
    @State private var stats: CafeStats?

    private let modelContainer: ModelContainer

    init(cafe: Cafe, modelContainer: ModelContainer) {
        self.cafe = cafe
        self.modelContainer = modelContainer
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Information") {
                    DetailRow(label: "Name", value: cafe.name)

                    if let address = cafe.address {
                        DetailRow(label: "Address", value: address)
                    }

                    if let city = cafe.city {
                        DetailRow(label: "City", value: city)
                    }

                    if let neighborhood = cafe.neighborhood {
                        DetailRow(label: "Neighborhood", value: neighborhood)
                    }

                    if let website = cafe.website {
                        Link(destination: URL(string: website) ?? URL(string: "https://example.com")!) {
                            HStack {
                                Text("Website")
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }

                    if let defaultOrder = cafe.defaultOrder {
                        DetailRow(label: "Default Order", value: defaultOrder)
                    }
                }

                if let latitude = cafe.latitude, let longitude = cafe.longitude {
                    Section("Location") {
                        Map(initialPosition: .region(MKCoordinateRegion(
                            center: CLLocationCoordinate2D(latitude: latitude, longitude: longitude),
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        ))) {
                            Marker(cafe.name, coordinate: CLLocationCoordinate2D(latitude: latitude, longitude: longitude))
                        }
                        .frame(height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }

                if let stats = stats {
                    Section("Statistics") {
                        DetailRow(label: "Total Visits", value: "\(stats.totalVisits)")

                        if stats.averageRating > 0 {
                            DetailRow(label: "Average Rating", value: String(format: "%.1f stars", stats.averageRating))
                        }

                        if let mostCommonDrink = stats.mostCommonDrink {
                            DetailRow(label: "Most Common Drink", value: mostCommonDrink)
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
                        Label("Log a Coffee Here", systemImage: "plus.circle.fill")
                    }
                }
            }
            .navigationTitle("Cafe Details")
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
                CafeFormView(cafe: cafe, modelContainer: modelContainer)
            }
            .sheet(isPresented: $showingAddEntry) {
                EntryFormView(preselectedCafe: cafe, modelContainer: modelContainer)
            }
            .alert("Delete Cafe", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Delete", role: .destructive) {
                    Task {
                        await deleteCafe()
                    }
                }
            } message: {
                Text("Are you sure you want to delete this cafe? This action cannot be undone.")
            }
            .task {
                await loadStats()
            }
        }
    }

    private func deleteCafe() async {
        let repository = CafeRepository(modelContainer: modelContainer)
        try? await repository.delete(cafe)
        dismiss()
    }

    private func loadStats() async {
        let entries = cafe.entries ?? []
        let totalVisits = entries.count

        let ratings = entries.compactMap { $0.rating }
        let averageRating = ratings.isEmpty ? 0.0 : Double(ratings.reduce(0, +)) / Double(ratings.count)

        let drinkGroups = Dictionary(grouping: entries) { $0.drinkName }
        let mostCommonDrink = drinkGroups.max { $0.value.count < $1.value.count }?.key

        let categoryGroups = Dictionary(grouping: entries) { $0.categoryName }
        let mostCommonCategory = categoryGroups.max { $0.value.count < $1.value.count }?.key

        stats = CafeStats(
            totalVisits: totalVisits,
            averageRating: averageRating,
            mostCommonDrink: mostCommonDrink,
            mostCommonCategory: mostCommonCategory
        )
    }
}

struct CafeStats {
    let totalVisits: Int
    let averageRating: Double
    let mostCommonDrink: String?
    let mostCommonCategory: String?
}
