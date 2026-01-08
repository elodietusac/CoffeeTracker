import SwiftUI

struct CoffeeSummaryRow: View {
    let metrics: SummaryMetrics
    let scope: TimeScope

    var body: some View {
        HStack(spacing: 20) {
            MetricView(
                icon: "cup.and.saucer.fill",
                value: "\(metrics.count)",
                label: scope == .all ? "Total" : scope.rawValue
            )

            Divider()

            MetricView(
                icon: "dollarsign.circle.fill",
                value: formatCurrency(metrics.spend),
                label: "Spend"
            )

            Divider()

            MetricView(
                icon: "star.fill",
                value: metrics.averageRating > 0 ? String(format: "%.1f", metrics.averageRating) : "—",
                label: "Avg Rating"
            )
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Summary: \(metrics.count) coffees, \(formatCurrency(metrics.spend)) spent, \(String(format: "%.1f", metrics.averageRating)) average rating")
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: amount as NSDecimalNumber) ?? "$0"
    }
}

struct MetricView: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.accentColor)
                .accessibilityHidden(true)

            Text(value)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)

            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
