import Foundation
import UserNotifications
import SwiftData

final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }
}

@MainActor
final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorizationIfNeeded() async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .notDetermined else { return }
        _ = try? await center.requestAuthorization(options: [.alert, .badge, .sound])
    }

    func rescheduleAll(context: ModelContext) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let settings = (try? context.fetch(FetchDescriptor<AppSettings>()).first) ?? AppSettings()
        let plants = (try? context.fetch(FetchDescriptor<Plant>())) ?? []

        for plant in plants {
            schedule(plant: plant, settings: settings)
        }
    }

    func reschedule(plant: Plant, context: ModelContext) {
        let id = identifier(for: plant)
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [id])
        let settings = (try? context.fetch(FetchDescriptor<AppSettings>()).first) ?? AppSettings()
        schedule(plant: plant, settings: settings)
    }

    func cancel(plant: Plant) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier(for: plant)])
    }

    private func schedule(plant: Plant, settings: AppSettings) {
        let schedule = WateringScheduleService.schedule(
            for: plant,
            hemisphere: settings.hemisphere
        )

        var fireDate = schedule.nextDate
        if fireDate < .now {
            fireDate = .now.addingTimeInterval(60)  // remind soon if overdue
        } else {
            var components = Calendar.current.dateComponents(
                [.year, .month, .day], from: fireDate
            )
            components.hour = settings.reminderHour
            components.minute = settings.reminderMinute
            if let composed = Calendar.current.date(from: components) {
                fireDate = composed
            }
        }

        let content = UNMutableNotificationContent()
        content.title = "Time to water \(plant.name)"
        content.body = "\(plant.species.commonName) — \(plant.species.careNotes)"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: fireDate
            ),
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: identifier(for: plant),
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }

    private func identifier(for plant: Plant) -> String {
        "watering.\(plant.persistentModelID.hashValue)"
    }
}
