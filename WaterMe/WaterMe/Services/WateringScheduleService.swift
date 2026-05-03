import Foundation

enum Season: String {
    case winter, spring, summer, fall

    var multiplier: Double {
        switch self {
        case .summer: return 0.7    // water more often (shorter interval)
        case .winter: return 1.6    // water less often (longer interval)
        case .spring, .fall: return 1.0
        }
    }

    var displayName: String {
        rawValue.capitalized
    }
}

struct WateringSchedule {
    let intervalDays: Int
    let nextDate: Date
    let isOverdue: Bool
    let daysUntilNext: Int
    let season: Season
}

enum WateringScheduleService {

    static func season(on date: Date, hemisphere: Hemisphere) -> Season {
        let month = Calendar.current.component(.month, from: date)
        let northern: Season
        switch month {
        case 12, 1, 2:  northern = .winter
        case 3, 4, 5:   northern = .spring
        case 6, 7, 8:   northern = .summer
        default:        northern = .fall
        }
        if hemisphere == .northern { return northern }
        switch northern {
        case .winter: return .summer
        case .summer: return .winter
        case .spring: return .fall
        case .fall:   return .spring
        }
    }

    static func interval(for plant: Plant, on date: Date, hemisphere: Hemisphere) -> Int {
        let season = season(on: date, hemisphere: hemisphere)
        let base = Double(plant.species.baseIntervalDays)
        let adjusted = base * season.multiplier
        return max(1, Int(adjusted.rounded()))
    }

    static func schedule(
        for plant: Plant,
        now: Date = .now,
        hemisphere: Hemisphere
    ) -> WateringSchedule {
        let season = season(on: now, hemisphere: hemisphere)
        let intervalDays = interval(for: plant, on: now, hemisphere: hemisphere)
        let last = plant.lastWateredAt ?? plant.dateAdded
        let next = Calendar.current.date(byAdding: .day, value: intervalDays, to: last) ?? now
        let days = Calendar.current.dateComponents([.day], from: now, to: next).day ?? 0
        return WateringSchedule(
            intervalDays: intervalDays,
            nextDate: next,
            isOverdue: next < now,
            daysUntilNext: days,
            season: season
        )
    }
}
