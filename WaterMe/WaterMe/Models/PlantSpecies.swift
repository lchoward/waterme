import Foundation

struct PlantSpecies: Identifiable, Hashable {
    let id: String
    let commonName: String
    let scientificName: String
    /// Baseline interval between waterings during temperate spring/fall, in days.
    let baseIntervalDays: Int
    let lightNeeds: String
    let soilTip: String
    let careNotes: String
    let proTip: String
}

enum PlantSpeciesLibrary {
    static let all: [PlantSpecies] = [
        PlantSpecies(
            id: "snake-plant",
            commonName: "Snake Plant",
            scientificName: "Dracaena trifasciata",
            baseIntervalDays: 14,
            lightNeeds: "Low to bright indirect light",
            soilTip: "Fast-draining cactus or succulent mix; never let it sit in water.",
            careNotes: "Let the soil dry out completely between waterings. Water less in winter.",
            proTip: "Snake plants store water in their leaves — when in doubt, wait another week."
        ),
        PlantSpecies(
            id: "pothos",
            commonName: "Pothos",
            scientificName: "Epipremnum aureum",
            baseIntervalDays: 7,
            lightNeeds: "Low to bright indirect light",
            soilTip: "Standard well-draining indoor potting mix.",
            careNotes: "Water when the top inch of soil feels dry. Drooping leaves perk back up after watering.",
            proTip: "Pothos thrive on slight neglect — overwatering causes yellow leaves."
        ),
        PlantSpecies(
            id: "monstera",
            commonName: "Monstera",
            scientificName: "Monstera deliciosa",
            baseIntervalDays: 9,
            lightNeeds: "Bright indirect light",
            soilTip: "Chunky aroid mix with bark, perlite, and peat for aeration.",
            careNotes: "Water when the top 2 inches of soil are dry. Loves humidity.",
            proTip: "Wipe the big leaves monthly so they can photosynthesize properly."
        ),
        PlantSpecies(
            id: "spider-plant",
            commonName: "Spider Plant",
            scientificName: "Chlorophytum comosum",
            baseIntervalDays: 7,
            lightNeeds: "Bright indirect light",
            soilTip: "Loose, well-draining potting mix.",
            careNotes: "Keep soil lightly moist in growing season. Sensitive to fluoride in tap water.",
            proTip: "Use filtered or rainwater if you see brown leaf tips."
        ),
        PlantSpecies(
            id: "peace-lily",
            commonName: "Peace Lily",
            scientificName: "Spathiphyllum",
            baseIntervalDays: 6,
            lightNeeds: "Medium to low indirect light",
            soilTip: "Rich, well-draining potting mix that holds some moisture.",
            careNotes: "Water when leaves start to droop slightly — they'll tell you when they're thirsty.",
            proTip: "Lukewarm water is gentler on the roots than cold tap water."
        ),
        PlantSpecies(
            id: "aloe-vera",
            commonName: "Aloe Vera",
            scientificName: "Aloe barbadensis miller",
            baseIntervalDays: 18,
            lightNeeds: "Bright direct or indirect light",
            soilTip: "Cactus or succulent mix with extra perlite.",
            careNotes: "Soak thoroughly, then let dry completely. Water much less in winter.",
            proTip: "If lower leaves get mushy, you're watering too often."
        ),
        PlantSpecies(
            id: "fiddle-leaf-fig",
            commonName: "Fiddle Leaf Fig",
            scientificName: "Ficus lyrata",
            baseIntervalDays: 9,
            lightNeeds: "Bright indirect light, near a window",
            soilTip: "Well-draining indoor mix with some bark for structure.",
            careNotes: "Water when the top 2 inches dry out. Hates being moved or drafts.",
            proTip: "Stick a chopstick in the soil — if it comes out clean and dry, water."
        ),
        PlantSpecies(
            id: "zz-plant",
            commonName: "ZZ Plant",
            scientificName: "Zamioculcas zamiifolia",
            baseIntervalDays: 16,
            lightNeeds: "Low to bright indirect light",
            soilTip: "Standard potting mix with added perlite for drainage.",
            careNotes: "Drought tolerant. Let soil dry fully between waterings.",
            proTip: "ZZs would rather be too dry than too wet — they store water in their rhizomes."
        ),
        PlantSpecies(
            id: "rubber-plant",
            commonName: "Rubber Plant",
            scientificName: "Ficus elastica",
            baseIntervalDays: 9,
            lightNeeds: "Bright indirect light",
            soilTip: "Well-draining peat-based mix.",
            careNotes: "Water when top inch of soil is dry. Drooping leaves usually mean thirsty.",
            proTip: "Dust the leaves regularly with a damp cloth for healthier growth."
        ),
        PlantSpecies(
            id: "succulent",
            commonName: "Succulent (mixed)",
            scientificName: "Various",
            baseIntervalDays: 14,
            lightNeeds: "Bright direct light",
            soilTip: "Gritty cactus mix with sand and perlite for sharp drainage.",
            careNotes: "Soak and dry. Water deeply, then leave alone until soil is bone dry.",
            proTip: "Water at the base, never on the leaves — it causes rot."
        ),
        PlantSpecies(
            id: "cactus",
            commonName: "Cactus",
            scientificName: "Cactaceae",
            baseIntervalDays: 21,
            lightNeeds: "Bright direct light",
            soilTip: "Cactus mix with extra pumice or coarse sand.",
            careNotes: "Water sparingly in summer, almost never in winter.",
            proTip: "In winter, many cacti go dormant — they may need water only once a month."
        ),
        PlantSpecies(
            id: "boston-fern",
            commonName: "Boston Fern",
            scientificName: "Nephrolepis exaltata",
            baseIntervalDays: 4,
            lightNeeds: "Bright indirect light",
            soilTip: "Peaty, moisture-retaining mix.",
            careNotes: "Keep soil consistently moist (not soggy). Loves high humidity.",
            proTip: "Mist regularly or sit on a pebble tray with water for humidity."
        ),
        PlantSpecies(
            id: "philodendron",
            commonName: "Philodendron",
            scientificName: "Philodendron hederaceum",
            baseIntervalDays: 7,
            lightNeeds: "Medium to bright indirect light",
            soilTip: "Loose, well-draining aroid mix.",
            careNotes: "Water when top inch is dry. Forgiving of occasional missed waterings.",
            proTip: "Yellow leaves = too much water; brown crispy edges = too little."
        ),
        PlantSpecies(
            id: "english-ivy",
            commonName: "English Ivy",
            scientificName: "Hedera helix",
            baseIntervalDays: 5,
            lightNeeds: "Bright indirect light",
            soilTip: "Rich, well-draining potting mix.",
            careNotes: "Keep evenly moist. Sensitive to dry indoor air — likes humidity.",
            proTip: "Prone to spider mites in dry homes — mist or shower it occasionally."
        ),
        PlantSpecies(
            id: "jade-plant",
            commonName: "Jade Plant",
            scientificName: "Crassula ovata",
            baseIntervalDays: 14,
            lightNeeds: "Bright direct light",
            soilTip: "Succulent mix with extra grit.",
            careNotes: "Water deeply but let dry out fully between. Reduce in winter.",
            proTip: "Wrinkly leaves = thirsty; mushy leaves = overwatered."
        )
    ]

    static let fallback = PlantSpecies(
        id: "unknown",
        commonName: "Unknown Plant",
        scientificName: "",
        baseIntervalDays: 7,
        lightNeeds: "Bright indirect light",
        soilTip: "Standard well-draining potting mix.",
        careNotes: "Water when the top inch of soil is dry.",
        proTip: "Observe your plant for a few weeks to learn its rhythm."
    )

    static func species(forID id: String) -> PlantSpecies? {
        all.first { $0.id == id }
    }
}
