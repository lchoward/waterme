import SwiftUI
import SwiftData
import UserNotifications

@main
struct WaterMeApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            modelContainer = try ModelContainer(
                for: Plant.self, WateringEvent.self, AppSettings.self
            )
        } catch {
            fatalError("Failed to initialize SwiftData container: \(error)")
        }

        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .task {
                    await NotificationService.shared.requestAuthorizationIfNeeded()
                    await NotificationService.shared.rescheduleAll(
                        context: modelContainer.mainContext
                    )
                }
        }
        .modelContainer(modelContainer)
    }
}
