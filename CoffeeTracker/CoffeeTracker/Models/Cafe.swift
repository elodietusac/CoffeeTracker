import Foundation
import SwiftData

@Model
final class Cafe {
    var id: UUID
    var name: String
    var address: String?
    var city: String?
    var neighborhood: String?
    var latitude: Double?
    var longitude: Double?
    var website: String?
    var defaultOrder: String?
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \CoffeeEntry.cafe)
    var entries: [CoffeeEntry]?

    init(
        id: UUID = UUID(),
        name: String,
        address: String? = nil,
        city: String? = nil,
        neighborhood: String? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        website: String? = nil,
        defaultOrder: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.city = city
        self.neighborhood = neighborhood
        self.latitude = latitude
        self.longitude = longitude
        self.website = website
        self.defaultOrder = defaultOrder
        self.createdAt = createdAt
    }
}
