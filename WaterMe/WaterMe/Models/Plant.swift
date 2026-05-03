import Foundation
import SwiftData

@Model
final class Plant {
    var name: String
    var speciesID: String
    var room: String
    var notes: String
    var dateAdded: Date
    @Relationship(deleteRule: .cascade, inverse: \WateringEvent.plant)
    var wateringEvents: [WateringEvent] = []

    init(
        name: String,
        speciesID: String,
        room: String = "",
        notes: String = "",
        dateAdded: Date = .now
    ) {
        self.name = name
        self.speciesID = speciesID
        self.room = room
        self.notes = notes
        self.dateAdded = dateAdded
    }

    var species: PlantSpecies {
        PlantSpeciesLibrary.species(forID: speciesID) ?? PlantSpeciesLibrary.fallback
    }

    var lastWateredAt: Date? {
        wateringEvents.map(\.date).max()
    }
}
