import SwiftUI
import SwiftData

struct CategoriesListView: View {
    @State private var viewModel: CategoriesListViewModel
    @State private var showingAddCategory = false
    @State private var selectedCategory: EntryCategory?

    private let modelContainer: ModelContainer

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        let categoryRepository = CategoryRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: CategoriesListViewModel(categoryRepository: categoryRepository))
    }

    var body: some View {
        NavigationStack {
            List {
                if viewModel.categories.isEmpty {
                    ContentUnavailableView(
                        "No Categories",
                        systemImage: "tag",
                        description: Text("Tap + to add your first category")
                    )
                } else {
                    ForEach(viewModel.categories) { category in
                        Button {
                            selectedCategory = category
                        } label: {
                            CategoryRow(category: category)
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                Task {
                                    await viewModel.deleteCategory(category)
                                }
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                    .onMove { source, destination in
                        Task {
                            await viewModel.moveCategory(from: source, to: destination)
                        }
                    }
                }
            }
            .navigationTitle("Categories")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddCategory = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Add category")
                }

                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
            }
            .sheet(isPresented: $showingAddCategory) {
                CategoryFormView(modelContainer: modelContainer)
            }
            .sheet(item: $selectedCategory) { category in
                CategoryDetailView(category: category, modelContainer: modelContainer)
            }
            .task {
                await viewModel.loadCategories()
            }
        }
    }
}

struct CategoryRow: View {
    let category: EntryCategory

    var body: some View {
        HStack(spacing: 12) {
            if let iconName = category.iconName {
                Image(systemName: iconName)
                    .font(.title2)
                    .foregroundColor(Color(hex: category.colorHex))
                    .frame(width: 32)
                    .accessibilityHidden(true)
            }

            Text(category.name)
                .font(.headline)

            Spacer()

            CategoryPill(category: category)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Category: \(category.name)")
    }
}
