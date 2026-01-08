import SwiftUI
import SwiftData

struct CafeFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: CafeFormViewModel

    init(cafe: Cafe? = nil, modelContainer: ModelContainer) {
        let cafeRepository = CafeRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: CafeFormViewModel(cafeRepository: cafeRepository, cafe: cafe))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Name", text: $viewModel.name)
                        .accessibilityLabel("Cafe name")

                    TextField("Address", text: $viewModel.address)
                        .accessibilityLabel("Address")

                    TextField("City", text: $viewModel.city)
                        .accessibilityLabel("City")

                    TextField("Neighborhood", text: $viewModel.neighborhood)
                        .accessibilityLabel("Neighborhood")
                }

                Section("Additional Information") {
                    TextField("Website", text: $viewModel.website)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .accessibilityLabel("Website URL")

                    TextField("Default Order", text: $viewModel.defaultOrder, axis: .vertical)
                        .lineLimit(2...4)
                        .accessibilityLabel("Default order notes")
                }
            }
            .navigationTitle(viewModel.cafe == nil ? "New Cafe" : "Edit Cafe")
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
