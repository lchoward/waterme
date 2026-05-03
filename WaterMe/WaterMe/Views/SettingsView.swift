import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var context
    @Query private var settingsList: [AppSettings]
    @StateObject private var locationService = LocationService()

    @State private var citySearch = ""
    @State private var reminderTime = Date.now

    private var settings: AppSettings? {
        settingsList.first
    }

    private func ensureSettings() -> AppSettings {
        if let existing = settingsList.first { return existing }
        let new = AppSettings()
        context.insert(new)
        try? context.save()
        return new
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Location") {
                    if let settings, settings.hasLocation {
                        LabeledContent("City", value: settings.locationName)
                        LabeledContent("Hemisphere", value: settings.hemisphere == .northern ? "Northern" : "Southern")
                        Text("Watering schedule adjusts for the season at this location.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Set your location so we can adjust schedules for the season.")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }

                    HStack {
                        TextField("City or address (e.g. San Francisco)", text: $citySearch)
                            .textInputAutocapitalization(.words)
                        Button("Set") {
                            Task { await applySearch() }
                        }
                        .disabled(citySearch.trimmingCharacters(in: .whitespaces).isEmpty
                                  || locationService.isResolving)
                    }

                    Button {
                        Task { await useCurrentLocation() }
                    } label: {
                        Label("Use current location", systemImage: "location.fill")
                    }
                    .disabled(locationService.isResolving)

                    if let err = locationService.lastError {
                        Text(err)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }

                Section("Reminders") {
                    DatePicker(
                        "Daily reminder time",
                        selection: $reminderTime,
                        displayedComponents: .hourAndMinute
                    )
                    .onChange(of: reminderTime) { _, newValue in
                        let s = ensureSettings()
                        let comps = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                        s.reminderHour = comps.hour ?? 9
                        s.reminderMinute = comps.minute ?? 0
                        Task { await NotificationService.shared.rescheduleAll(context: context) }
                    }
                    Text("We'll send a notification at this time on days when something needs water.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("About") {
                    LabeledContent("Plants in library", value: "\(PlantSpeciesLibrary.all.count)")
                    Text("Schedules are adjusted by ±30–60% based on summer/winter at your location's hemisphere.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                let s = ensureSettings()
                var components = DateComponents()
                components.hour = s.reminderHour
                components.minute = s.reminderMinute
                if let date = Calendar.current.date(from: components) {
                    reminderTime = date
                }
            }
        }
    }

    private func applySearch() async {
        guard let resolved = await locationService.resolve(searchText: citySearch) else { return }
        let s = ensureSettings()
        s.locationName = resolved.name
        s.latitude = resolved.latitude
        s.longitude = resolved.longitude
        citySearch = ""
        await NotificationService.shared.rescheduleAll(context: context)
    }

    private func useCurrentLocation() async {
        guard let resolved = await locationService.resolveCurrentLocation() else { return }
        let s = ensureSettings()
        s.locationName = resolved.name
        s.latitude = resolved.latitude
        s.longitude = resolved.longitude
        await NotificationService.shared.rescheduleAll(context: context)
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [Plant.self, WateringEvent.self, AppSettings.self], inMemory: true)
}
