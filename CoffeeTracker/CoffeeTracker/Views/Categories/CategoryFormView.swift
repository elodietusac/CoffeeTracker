import SwiftUI
import SwiftData

struct CategoryFormView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: CategoryFormViewModel

    init(category: EntryCategory? = nil, modelContainer: ModelContainer) {
        let categoryRepository = CategoryRepository(modelContainer: modelContainer)
        _viewModel = State(initialValue: CategoryFormViewModel(categoryRepository: categoryRepository, category: category))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Basic Information") {
                    TextField("Name", text: $viewModel.name)
                        .accessibilityLabel("Category name")
                }

                Section("Appearance") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Color")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 44))], spacing: 12) {
                            ForEach(Color.categoryPresets, id: \.hex) { preset in
                                Button {
                                    viewModel.colorHex = preset.hex
                                } label: {
                                    Circle()
                                        .fill(preset.color)
                                        .frame(width: 44, height: 44)
                                        .overlay(
                                            Circle()
                                                .stroke(
                                                    viewModel.colorHex == preset.hex ? Color.primary : Color.clear,
                                                    lineWidth: 3
                                                )
                                        )
                                }
                                .accessibilityLabel("\(preset.name) color")
                                .accessibilityAddTraits(viewModel.colorHex == preset.hex ? [.isSelected] : [])
                            }
                        }
                    }

                    TextField("Icon (SF Symbol name)", text: $viewModel.iconName)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .accessibilityLabel("SF Symbol icon name")

                    if !viewModel.iconName.isEmpty {
                        HStack {
                            Text("Preview")
                                .foregroundColor(.secondary)
                            Spacer()
                            Image(systemName: viewModel.iconName)
                                .font(.title2)
                                .foregroundColor(Color(hex: viewModel.colorHex))
                        }
                    }
                }

                Section("Preview") {
                    HStack {
                        Spacer()
                        CategoryPill(
                            category: EntryCategory(
                                name: viewModel.name.isEmpty ? "Sample" : viewModel.name,
                                colorHex: viewModel.colorHex,
                                iconName: viewModel.iconName.isEmpty ? nil : viewModel.iconName
                            )
                        )
                        Spacer()
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle(viewModel.category == nil ? "New Category" : "Edit Category")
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
