import SwiftUI

struct InsightsRow: View {
    let title: String
    let icon: String
    let items: [TopItem]

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Label {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                } icon: {
                    Image(systemName: icon)
                        .foregroundColor(.accentColor)
                }

                if items.isEmpty {
                    Text("No data yet")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                            HStack(spacing: 4) {
                                Text("\(index + 1).")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .frame(width: 16, alignment: .trailing)

                                Text(item.name)
                                    .font(.caption)
                                    .foregroundColor(.primary)

                                Text("(\(item.count))")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(items.map { $0.name }.joined(separator: ", "))")
    }
}
