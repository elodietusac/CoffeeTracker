import SwiftUI
import SwiftData

struct EntryFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: EntryFormViewModel
    @State private var showingCafeForm = false
    @State private var showingDrinkForm = false
    @State private var showingCategoryForm = false

    private let modelContainer: ModelContainer

    init(
        entry: CoffeeEntry? = nil,
        preselectedCafe: Cafe? = nil,
        preselectedDrink: Drink? = nil,
        preselectedCategory: EntryCategory? = nil,
        modelContainer: ModelContainer
    ) {
        self.modelContainer = modelContainer

        let entryRepository = CoffeeEntryRepository(modelContainer: modelContainer)
        let cafeRepository = CafeRepository(modelContainer: modelContainer)
        let drinkRepository = DrinkRepository(modelContainer: modelContainer)
        let categoryRepository = CategoryRepository(modelContainer: modelContainer)

        _viewModel = State(initialValue: EntryFormViewModel(
            entryRepository: entryRepository,
            cafeRepository: cafeRepository,
            drinkRepository: drinkRepository,
            categoryRepository: categoryRepository,
            entry: entry,
            preselectedCafe: preselectedCafe,
            preselectedDrink: preselectedDrink,
            preselectedCategory: preselectedCategory
        ))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DatePicker("Date & Time", selection: $viewModel.date, displayedComponents: [.date, .hourAndMinute])
                        .accessibilityLabel("Select date and time")
                }

                Section("Required") {
                    Picker("Cafe", selection: $viewModel.selectedCafe) {
                        Text("Select Cafe").tag(nil as Cafe?)
                        ForEach(viewModel.cafes, id: \.id) { cafe in
                            Text(cafe.name).tag(cafe as Cafe?)
                        }
                    }
                    .accessibilityLabel("Select cafe")

                    Button {
                        showingCafeForm = true
                    } label: {
                        Label("Add New Cafe", systemImage: "plus.circle.fill")
                    }

                    Picker("Drink", selection: $viewModel.selectedDrink) {
                        Text("Select Drink").tag(nil as Drink?)
                        ForEach(viewModel.drinks, id: \.id) { drink in
                            Text(drink.name).tag(drink as Drink?)
                        }
                    }
                    .accessibilityLabel("Select drink")

                    Button {
                        showingDrinkForm = true
                    } label: {
                        Label("Add New Drink", systemImage: "plus.circle.fill")
                    }

                    Picker("Category", selection: $viewModel.selectedCategory) {
                        Text("Select Category").tag(nil as EntryCategory?)
                        ForEach(viewModel.categories, id: \.id) { category in
                            HStack {
                                if let iconName = category.iconName {
                                    Image(systemName: iconName)
                                }
                                Text(category.name)
                            }
                            .tag(category as EntryCategory?)
                        }
                    }
                    .accessibilityLabel("Select category")

                    Button {
                        showingCategoryForm = true
                    } label: {
                        Label("Add New Category", systemImage: "plus.circle.fill")
                    }
                }

                Section("Drink Details") {
                    Picker("Temperature", selection: $viewModel.selectedTemperature) {
                        ForEach(Temperature.allCases, id: \.self) { temp in
                            Text(temp.rawValue).tag(temp)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Select temperature")

                    Picker("Size", selection: $viewModel.selectedSize) {
                        Text("None").tag(nil as DrinkSize?)
                        ForEach(DrinkSize.allCases, id: \.self) { size in
                            Text(size.rawValue).tag(size as DrinkSize?)
                        }
                    }

                    TextField("Milk Type", text: $viewModel.milk)
                        .autocorrectionDisabled()

                    TextField("Syrup/Flavor", text: $viewModel.syrupOrFlavor)
                        .autocorrectionDisabled()

                    TextField("Price", text: $viewModel.price)
                        .keyboardType(.decimalPad)
                }

                Section("Rating") {
                    StarRating(rating: $viewModel.rating)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }

                Section("Notes") {
                    TextEditor(text: $viewModel.notes)
                        .frame(minHeight: 100)
                        .accessibilityLabel("Notes")
                }

                Section("Tags") {
                    TagsEditor(tags: $viewModel.tags)
                }

                Section {
                    Toggle("Favorite", isOn: $viewModel.isFavorite)
                        .accessibilityLabel("Mark as favorite")
                }
            }
            .navigationTitle(viewModel.entry == nil ? "New Entry" : "Edit Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        Task {
                            do {
                                try await viewModel.save()
                                dismiss()
                            } catch {
                                viewModel.error = error
                            }
                        }
                    }
                    .disabled(!viewModel.isValid)
                }
            }
            .task {
                await viewModel.loadData()
            }
            .sheet(isPresented: $showingCafeForm) {
                CafeFormView(modelContainer: modelContainer)
            }
            .sheet(isPresented: $showingDrinkForm) {
                DrinkFormView(modelContainer: modelContainer)
            }
            .sheet(isPresented: $showingCategoryForm) {
                CategoryFormView(modelContainer: modelContainer)
            }
            .alert("Error", isPresented: .constant(viewModel.error != nil)) {
                Button("OK") {
                    viewModel.error = nil
                }
            } message: {
                if let error = viewModel.error {
                    Text(error.localizedDescription)
                }
            }
        }
    }
}
