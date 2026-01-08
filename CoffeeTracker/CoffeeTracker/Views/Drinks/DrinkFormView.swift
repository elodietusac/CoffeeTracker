import SwiftUI
import SwiftData

struct DrinkFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: DrinkFormViewModel

    init(drink: Drink? = nil, modelContainer: ModelContainer) {
        let drinkRepository = DrinkRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: DrinkFormViewModel(drinkRepository: drinkRepository, drink: drink))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Name", text: $viewModel.name)
                        .accessibilityLabel("Drink name")

                    Picker("Category", selection: $viewModel.category) {
                        ForEach(DrinkType.allCases, id: \.self) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }
                    .accessibilityLabel("Drink category")
                }

                Section("Defaults") {
                    TextField("Default Milk", text: $viewModel.defaultMilk)
                        .accessibilityLabel("Default milk type")

                    Picker("Default Size", selection: $viewModel.defaultSize) {
                        Text("None").tag(nil as DrinkSize?)
                        ForEach(DrinkSize.allCases, id: \.self) { size in
                            Text(size.rawValue).tag(size as DrinkSize?)
                        }
                    }
                    .accessibilityLabel("Default size")
                }
            }
            .navigationTitle(viewModel.drink == nil ? "New Drink" : "Edit Drink")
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
