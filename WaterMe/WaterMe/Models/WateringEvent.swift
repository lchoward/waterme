import Foundation
import SwiftData

@Model
final class WateringEvent {
    var date: Date
    var note: String
    var plant: Plant?

    init(date: Date = .now, note: String = "", plant: Plant? = nil) {
        self.date = date
        self.note = note
        self.plant = plant
    }
}
