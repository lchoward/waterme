# WaterMe

iOS app to help you remember to water your plants.

## What it does

- Keep a list of plants you own (snake plant, monstera, pothos, succulents, etc.)
- Set your location (city or "use current location") so schedules adjust for your hemisphere and season
- Each plant gets a watering interval based on its species, shortened in summer and lengthened in winter
- Tap "I watered it now" (or swipe on the list) to log a watering — the next reminder reschedules automatically
- Local notifications fire at your chosen reminder time on the day a plant needs water
- Per-species care guide: light needs, how to water, soil tip, and a pro tip

## Built-in species library

15 common houseplants with baseline intervals and care notes: Snake Plant, Pothos, Monstera, Spider Plant, Peace Lily, Aloe Vera, Fiddle Leaf Fig, ZZ Plant, Rubber Plant, Succulent, Cactus, Boston Fern, Philodendron, English Ivy, Jade Plant.

## Stack

- SwiftUI + SwiftData (iOS 17+)
- CoreLocation for geocoding / current location
- UserNotifications for local reminders

## How to run

1. Open `WaterMe/WaterMe.xcodeproj` in Xcode 15 or later
2. Select an iOS 17+ simulator (or your device)
3. Hit Run

If you build to a physical device, set your Team in the target's Signing & Capabilities tab.

## Project layout

```
WaterMe/
├── WaterMe.xcodeproj/
└── WaterMe/
    ├── WaterMeApp.swift          # @main entry point, SwiftData container setup
    ├── ContentView.swift         # Tab root
    ├── Models/
    │   ├── Plant.swift
    │   ├── WateringEvent.swift
    │   ├── AppSettings.swift
    │   └── PlantSpecies.swift    # Species library + care content
    ├── Views/
    │   ├── PlantListView.swift
    │   ├── PlantDetailView.swift
    │   ├── AddPlantView.swift
    │   └── SettingsView.swift
    ├── Services/
    │   ├── WateringScheduleService.swift   # season-adjusted intervals
    │   ├── NotificationService.swift       # local reminders
    │   └── LocationService.swift           # CoreLocation + geocoding
    ├── Resources/Info.plist
    ├── Assets.xcassets/
    └── Preview Content/
```

## Roadmap

- Natural-language input (e.g. "I watered the monstera yesterday")
- Climate-aware schedules using historical weather data, not just season
- Photos for each plant
- Apple Watch complication
- Custom species creation
