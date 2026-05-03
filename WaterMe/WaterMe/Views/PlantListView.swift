import SwiftUI
import SwiftData

struct PlantListView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Plant.name) private var plants: [Plant]
    @Query private var settingsList: [AppSettings]
    @State private var showingAdd = false

    private var hemisphere: Hemisphere {
        settingsList.first?.hemisphere ?? .northern
    }

    private var sortedPlants: [Plant] {
        plants.sorted { lhs, rhs in
            let l = WateringScheduleService.schedule(for: lhs, hemisphere: hemisphere).nextDate
            let r = WateringScheduleService.schedule(for: rhs, hemisphere: hemisphere).nextDate
            return l < r
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if plants.isEmpty {
                    EmptyPlantsView { showingAdd = true }
                } else {
                    List {
                        ForEach(sortedPlants) { plant in
                            NavigationLink(value: plant) {
                                PlantRow(plant: plant, hemisphere: hemisphere)
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    waterNow(plant)
                                } label: {
                                    Label("Watered", systemImage: "drop.fill")
                                }
                                .tint(.blue)
                            }
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("My Plants")
            .navigationDestination(for: Plant.self) { plant in
                PlantDetailView(plant: plant)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddPlantView()
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            let plant = sortedPlants[index]
            NotificationService.shared.cancel(plant: plant)
            context.delete(plant)
        }
    }

    private func waterNow(_ plant: Plant) {
        let event = WateringEvent(date: .now, plant: plant)
        context.insert(event)
        NotificationService.shared.reschedule(plant: plant, context: context)
    }
}

private struct PlantRow: View {
    let plant: Plant
    let hemisphere: Hemisphere

    var body: some View {
        let schedule = WateringScheduleService.schedule(for: plant, hemisphere: hemisphere)
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(schedule.isOverdue ? Color.orange.opacity(0.2) : Color.green.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: schedule.isOverdue ? "drop.fill" : "leaf.fill")
                    .foregroundStyle(schedule.isOverdue ? .orange : .green)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(plant.name)
                    .font(.headline)
                Text(plant.species.commonName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(schedule.isOverdue ? "Overdue" : nextLabel(days: schedule.daysUntilNext))
                    .font(.subheadline)
                    .foregroundStyle(schedule.isOverdue ? .orange : .primary)
                Text("every \(schedule.intervalDays)d")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func nextLabel(days: Int) -> String {
        if days == 0 { return "Today" }
        if days == 1 { return "Tomorrow" }
        return "in \(days)d"
    }
}

private struct EmptyPlantsView: View {
    let onAdd: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "leaf.circle")
                .font(.system(size: 64))
                .foregroundStyle(.green)
            Text("No plants yet")
                .font(.title2.bold())
            Text("Add your first plant to start getting personalized watering reminders.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 40)
            Button {
                onAdd()
            } label: {
                Label("Add a Plant", systemImage: "plus")
                    .padding(.horizontal)
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    PlantListView()
        .modelContainer(for: [Plant.self, WateringEvent.self, AppSettings.self], inMemory: true)
}
