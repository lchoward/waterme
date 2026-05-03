import SwiftUI
import SwiftData

struct AddPlantView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var room = ""
    @State private var speciesID = PlantSpeciesLibrary.all.first?.id ?? ""
    @State private var startWatered = true

    private var species: PlantSpecies {
        PlantSpeciesLibrary.species(forID: speciesID) ?? PlantSpeciesLibrary.fallback
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Plant") {
                    TextField("Name (e.g. Living room snake plant)", text: $name)
                    TextField("Room (optional)", text: $room)
                }

                Section("Species") {
                    Picker("Type", selection: $speciesID) {
                        ForEach(PlantSpeciesLibrary.all) { sp in
                            Text(sp.commonName).tag(sp.id)
                        }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(species.scientificName)
                            .font(.caption)
                            .italic()
                            .foregroundStyle(.secondary)
                        Text("Baseline: water every \(species.baseIntervalDays) days")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(species.careNotes)
                            .font(.footnote)
                            .padding(.top, 4)
                    }
                }

                Section {
                    Toggle("Just watered (starts schedule today)", isOn: $startWatered)
                } footer: {
                    Text("If off, we'll assume it needs watering soon and remind you.")
                }
            }
            .navigationTitle("Add Plant")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") { add() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func add() {
        let plant = Plant(
            name: name.trimmingCharacters(in: .whitespaces),
            speciesID: speciesID,
            room: room.trimmingCharacters(in: .whitespaces)
        )
        context.insert(plant)
        if startWatered {
            let event = WateringEvent(date: .now, plant: plant)
            context.insert(event)
        }
        NotificationService.shared.reschedule(plant: plant, context: context)
        dismiss()
    }
}

#Preview {
    AddPlantView()
        .modelContainer(for: [Plant.self, WateringEvent.self, AppSettings.self], inMemory: true)
}
