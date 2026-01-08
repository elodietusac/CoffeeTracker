import SwiftUI

struct CategoryPillsView: View {
    let categories: [EntryCategory]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(categories.prefix(2)) { category in
                HStack(spacing: 3) {
                    if let iconName = category.iconName {
                        Image(systemName: iconName)
                            .font(.caption2)
                    }

                    Text(category.name)
                        .font(.caption2)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color(hex: category.colorHex).opacity(0.2))
                .foregroundColor(Color(hex: category.colorHex))
                .clipShape(Capsule())
            }
        }
    }
}
