import SwiftUI

struct PolishedCoffeeEntryRow: View {
    let entry: CoffeeEntry

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Leading icon
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.15))
                    .frame(width: 44, height: 44)

                Image(systemName: drinkIcon)
                    .font(.title3)
                    .foregroundColor(.accentColor)
            }
            .accessibilityHidden(true)

            // Main content
            VStack(alignment: .leading, spacing: 6) {
                // Drink name
                Text(entry.drinkName)
                    .font(.headline)
                    .foregroundColor(.primary)

                // Cafe name
                Text(entry.cafeName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                // Category pills
                if let category = entry.category {
                    CategoryPillsView(categories: [category])
                }

                // Date (optional, subtle)
                Text(entry.date, style: .date)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Trailing: price and rating
            VStack(alignment: .trailing, spacing: 4) {
                if let price = entry.price {
                    Text(formatCurrency(price))
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                }

                if let rating = entry.rating {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.caption)
                        Text("\(rating)")
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    .foregroundColor(.yellow)
                }

                if entry.isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundColor(.pink)
                }
            }
        }
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityDescription)
    }

    private var drinkIcon: String {
        // Map drink types to SF Symbols
        guard let drink = entry.drink else { return "cup.and.saucer" }

        switch drink.category {
        case .espresso:
            return "cup.and.saucer"
        case .pourOver:
            return "drop.fill"
        case .coldBrew:
            return "snowflake"
        case .other:
            return "mug.fill"
        }
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0"
    }

    private var accessibilityDescription: String {
        var parts: [String] = [entry.drinkName, "at", entry.cafeName]

        if let rating = entry.rating {
            parts.append("Rating \(rating) out of 5")
        }

        if let price = entry.price {
            parts.append(formatCurrency(price))
        }

        if entry.isFavorite {
            parts.append("Favorite")
        }

        return parts.joined(separator: ", ")
    }
}
