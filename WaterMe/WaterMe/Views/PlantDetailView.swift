import SwiftUI
import SwiftData

struct PlantDetailView: View {
    @Bindable var plant: Plant
    @Environment(\.modelContext) private var context
    @Query private var settingsList: [AppSettings]

    @State private var showingLogSheet = false

    private var hemisphere: Hemisphere {
        settingsList.first?.hemisphere ?? .northern
    }

    var body: some View {
        let schedule = WateringScheduleService.schedule(for: plant, hemisphere: hemisphere)

        Form {
            Section {
                LabeledContent("Species", value: plant.species.commonName)
                if !plant.species.scientificName.isEmpty {
                    LabeledContent("Scientific name") {
                        Text(plant.species.scientificName)
                            .italic()
                            .foregroundStyle(.secondary)
                    }
                }
                if !plant.room.isEmpty {
                    LabeledContent("Location", value: plant.room)
                }
            }

            Section("Schedule") {
                LabeledContent("Season", value: schedule.season.displayName)
                LabeledContent("Water every", value: "\(schedule.intervalDays) days")
                if let last = plant.lastWateredAt {
                    LabeledContent("Last watered", value: last.formatted(date: .abbreviated, time: .shortened))
                } else {
                    LabeledContent("Last watered", value: "Never")
                }
                LabeledContent("Next") {
                    Text(schedule.isOverdue
                         ? "Overdue"
                         : schedule.nextDate.formatted(date: .abbreviated, time: .omitted))
                        .foregroundStyle(schedule.isOverdue ? .orange : .primary)
                }
            }

            Section {
                Button {
                    waterNow()
                } label: {
                    Label("I watered it now", systemImage: "drop.fill")
                }
                Button {
                    showingLogSheet = true
                } label: {
                    Label("Log a past watering", systemImage: "calendar.badge.plus")
                }
            }

            Section("Care guide") {
                CareRow(icon: "sun.max.fill", title: "Light", text: plant.species.lightNeeds, tint: .yellow)
                CareRow(icon: "drop.fill", title: "How to water", text: plant.species.careNotes, tint: .blue)
                CareRow(icon: "tray.full.fill", title: "Soil", text: plant.species.soilTip, tint: .brown)
                CareRow(icon: "lightbulb.fill", title: "Pro tip", text: plant.species.proTip, tint: .orange)
            }

            Section("Notes") {
                TextField("Personal notes", text: $plant.notes, axis: .vertical)
                    .lineLimit(3...8)
            }

            if !plant.wateringEvents.isEmpty {
                Section("History") {
                    ForEach(plant.wateringEvents.sorted(by: { $0.date > $1.date })) { event in
                        HStack {
                            Image(systemName: "drop.fill")
                                .foregroundStyle(.blue)
                            Text(event.date.formatted(date: .abbreviated, time: .shortened))
                            if !event.note.isEmpty {
                                Spacer()
                                Text(event.note)
                                    .foregroundStyle(.secondary)
                                    .font(.caption)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(plant.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingLogSheet) {
            LogWateringSheet(plant: plant)
        }
    }

    private func waterNow() {
        let event = WateringEvent(date: .now, plant: plant)
        context.insert(event)
        NotificationService.shared.reschedule(plant: plant, context: context)
    }
}

private struct CareRow: View {
    let icon: String
    let title: String
    let text: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .foregroundStyle(tint)
                Text(title).font(.subheadline.bold())
            }
            Text(text)
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

private struct LogWateringSheet: View {
    let plant: Plant
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var date = Date.now
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("When", selection: $date, in: ...Date.now)
                TextField("Note (optional)", text: $note, axis: .vertical)
                    .lineLimit(2...4)
            }
            .navigationTitle("Log watering")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let event = WateringEvent(date: date, note: note, plant: plant)
                        context.insert(event)
                        NotificationService.shared.reschedule(plant: plant, context: context)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
