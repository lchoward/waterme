import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        TabView {
            PlantListView()
                .tabItem {
                    Label("Plants", systemImage: "leaf.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Plant.self, WateringEvent.self, AppSettings.self], inMemory: true)
}
