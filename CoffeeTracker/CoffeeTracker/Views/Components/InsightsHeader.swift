import SwiftUI

struct InsightsHeader: View {
    let stats: MonthlyStats

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                InsightCard(
                    title: "This Month",
                    value: "\(stats.totalEntries)",
                    icon: "cup.and.saucer.fill"
                )

                InsightCard(
                    title: "Spend",
                    value: formatCurrency(stats.totalSpend),
                    icon: "dollarsign.circle.fill"
                )

                InsightCard(
                    title: "Avg Rating",
                    value: String(format: "%.1f", stats.averageRating),
                    icon: "star.fill"
                )
            }

            if !stats.topCafes.isEmpty || !stats.topDrinks.isEmpty || !stats.topCategories.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    if !stats.topCafes.isEmpty {
                        TopItemsRow(title: "Top Cafes", items: stats.topCafes)
                    }

                    if !stats.topDrinks.isEmpty {
                        TopItemsRow(title: "Top Drinks", items: stats.topDrinks)
                    }

                    if !stats.topCategories.isEmpty {
                        TopItemsRow(title: "Top Categories", items: stats.topCategories)
                    }
                }
                .font(.caption)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0"
    }
}

struct InsightCard: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.accentColor)
                .accessibilityHidden(true)

            Text(value)
                .font(.headline)
                .fontWeight(.bold)

            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
}

struct TopItemsRow: View {
    let title: String
    let items: [(name: String, count: Int)]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)

            HStack(spacing: 8) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    HStack(spacing: 4) {
                        Text("\(index + 1).")
                            .foregroundColor(.secondary)
                        Text(item.name)
                            .fontWeight(.medium)
                        Text("(\(item.count))")
                            .foregroundColor(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(item.name), \(item.count) times")

                    if index < items.count - 1 {
                        Text("•")
                            .foregroundColor(.secondary)
                            .accessibilityHidden(true)
                    }
                }
            }
        }
    }
}
