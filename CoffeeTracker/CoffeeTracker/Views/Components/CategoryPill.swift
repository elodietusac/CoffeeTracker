import SwiftUI

struct CategoryPill: View {
    let category: EntryCategory
    let compact: Bool

    init(category: EntryCategory, compact: Bool = false) {
        self.category = category
        self.compact = compact
    }

    var body: some View {
        HStack(spacing: 4) {
            if let iconName = category.iconName {
                Image(systemName: iconName)
                    .font(compact ? .caption2 : .caption)
            }

            Text(category.name)
                .font(compact ? .caption2 : .caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, compact ? 6 : 8)
        .padding(.vertical, compact ? 3 : 4)
        .background(Color(hex: category.colorHex).opacity(0.2))
        .foregroundColor(Color(hex: category.colorHex))
        .clipShape(Capsule())
        .accessibilityLabel("Category: \(category.name)")
    }
}
