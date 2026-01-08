import SwiftUI

enum TopListType {
    case cafes
    case drinks
    case categories

    var title: String {
        switch self {
        case .cafes: return "Top Cafes"
        case .drinks: return "Top Drinks"
        case .categories: return "Top Categories"
        }
    }

    var icon: String {
        switch self {
        case .cafes: return "building.2.fill"
        case .drinks: return "cup.and.saucer.fill"
        case .categories: return "tag.fill"
        }
    }
}

struct TopListDetailView: View {
    let type: TopListType
    let items: [TopItem]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if items.isEmpty {
                    ContentUnavailableView(
                        "No Data",
                        systemImage: type.icon,
                        description: Text("No entries for this time period")
                    )
                } else {
                    ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                        HStack {
                            // Rank badge
                            ZStack {
                                Circle()
                                    .fill(rankColor(for: index))
                                    .frame(width: 32, height: 32)

                                Text("\(index + 1)")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name)
                                    .font(.headline)

                                Text("\(item.count) \(item.count == 1 ? "entry" : "entries")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.leading, 8)

                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle(type.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func rankColor(for index: Int) -> Color {
        switch index {
        case 0: return .yellow
        case 1: return .gray
        case 2: return .brown
        default: return .accentColor
        }
    }
}
