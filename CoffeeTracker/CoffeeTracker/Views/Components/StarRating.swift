import SwiftUI

struct StarRating: View {
    @Binding var rating: Int?
    let editable: Bool

    init(rating: Binding<Int?>, editable: Bool = true) {
        self._rating = rating
        self.editable = editable
    }

    var body: some View {
        HStack(spacing: 8) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: starIcon(for: star))
                    .foregroundColor(.yellow)
                    .font(.title3)
                    .onTapGesture {
                        if editable {
                            if rating == star {
                                rating = nil
                            } else {
                                rating = star
                            }
                        }
                    }
                    .accessibilityLabel("\(star) star\(star == 1 ? "" : "s")")
                    .accessibilityAddTraits(editable ? .isButton : [])
            }
        }
    }

    private func starIcon(for star: Int) -> String {
        guard let rating = rating else { return "star" }
        return star <= rating ? "star.fill" : "star"
    }
}

struct StarRatingDisplay: View {
    let rating: Int?

    var body: some View {
        if let rating = rating {
            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { star in
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .foregroundColor(.yellow)
                        .font(.caption)
                }
            }
            .accessibilityLabel("\(rating) out of 5 stars")
        }
    }
}
