import Foundation
import SwiftData

@Model
final class AppSettings {
    var locationName: String
    var latitude: Double
    var longitude: Double
    var reminderHour: Int
    var reminderMinute: Int

    init(
        locationName: String = "",
        latitude: Double = 0,
        longitude: Double = 0,
        reminderHour: Int = 9,
        reminderMinute: Int = 0
    ) {
        self.locationName = locationName
        self.latitude = latitude
        self.longitude = longitude
        self.reminderHour = reminderHour
        self.reminderMinute = reminderMinute
    }

    var hasLocation: Bool {
        !locationName.isEmpty
    }

    var hemisphere: Hemisphere {
        latitude >= 0 ? .northern : .southern
    }
}

enum Hemisphere {
    case northern, southern
}
