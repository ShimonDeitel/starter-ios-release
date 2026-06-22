import SwiftUI
import SwiftData

// MARK: - SwiftData Models

@Model
final class StarterModel {
    var id: UUID
    var name: String
    var createdDate: Date
    var feedRatio: String   // e.g. "1:1:1"
    var scheduleHour: Int   // hour of day for reminder
    var scheduleMinute: Int

    init(id: UUID = UUID(), name: String, createdDate: Date = .now,
         feedRatio: String = "1:1:1", scheduleHour: Int = 8, scheduleMinute: Int = 0) {
        self.id = id
        self.name = name
        self.createdDate = createdDate
        self.feedRatio = feedRatio
        self.scheduleHour = scheduleHour
        self.scheduleMinute = scheduleMinute
    }
}

@Model
final class Feeding {
    var id: UUID
    var starterId: UUID
    var date: Date
    var flourGrams: Double
    var waterGrams: Double
    var riseHours: Double
    var peakHeight: Double   // in cm
    var notes: String

    init(id: UUID = UUID(), starterId: UUID, date: Date = .now,
         flourGrams: Double = 50, waterGrams: Double = 50,
         riseHours: Double = 4, peakHeight: Double = 0, notes: String = "") {
        self.id = id
        self.starterId = starterId
        self.date = date
        self.flourGrams = flourGrams
        self.waterGrams = waterGrams
        self.riseHours = riseHours
        self.peakHeight = peakHeight
        self.notes = notes
    }
}

@Model
final class FeedStreak {
    var id: UUID
    var starterId: UUID
    var currentCount: Int
    var lastFedDate: Date?

    init(id: UUID = UUID(), starterId: UUID, currentCount: Int = 0, lastFedDate: Date? = nil) {
        self.id = id
        self.starterId = starterId
        self.currentCount = currentCount
        self.lastFedDate = lastFedDate
    }
}

// MARK: - AppModel

@MainActor
final class AppModel: ObservableObject {
    let container: ModelContainer
    weak var store: Store?

    @Published private(set) var starters: [StarterModel] = []
    @Published private(set) var feedings: [Feeding] = []
    @Published private(set) var streaks: [FeedStreak] = []

    init(container: ModelContainer) {
        self.container = container
        reload()
    }

    static func makeContainer() -> ModelContainer {
        let schema = Schema([StarterModel.self, Feeding.self, FeedStreak.self])
        do {
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            let fallback = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            return (try? ModelContainer(for: schema, configurations: [fallback]))!
        }
    }

    func reload() {
        let ctx = container.mainContext
        starters = (try? ctx.fetch(FetchDescriptor<StarterModel>(sortBy: [SortDescriptor(\.createdDate)]))) ?? []
        feedings = (try? ctx.fetch(FetchDescriptor<Feeding>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        streaks = (try? ctx.fetch(FetchDescriptor<FeedStreak>())) ?? []

        // Ensure default starter exists
        if starters.isEmpty {
            let s = StarterModel(name: "My Starter")
            ctx.insert(s)
            let streak = FeedStreak(starterId: s.id)
            ctx.insert(streak)
            try? ctx.save()
            starters = [s]
            self.streaks = [streak]
        }
    }

    func refresh() { reload() }

    // MARK: - Primary starter helpers

    var primaryStarter: StarterModel? { starters.first }

    var todayFeedings: [Feeding] {
        let cal = Calendar.current
        return feedings.filter { cal.isDateInToday($0.date) }
    }

    var fedToday: Bool { !todayFeedings.isEmpty }

    func streak(for starterId: UUID) -> FeedStreak? {
        streaks.first { $0.starterId == starterId }
    }

    func lastFeeding(for starterId: UUID) -> Feeding? {
        feedings.first { $0.starterId == starterId }
    }

    // MARK: - Log a feeding

    func logFeeding(for starter: StarterModel, flour: Double, water: Double,
                    riseHours: Double, peakHeight: Double, notes: String) {
        let ctx = container.mainContext
        let feeding = Feeding(starterId: starter.id, date: .now,
                              flourGrams: flour, waterGrams: water,
                              riseHours: riseHours, peakHeight: peakHeight, notes: notes)
        ctx.insert(feeding)

        // Update streak
        let cal = Calendar.current
        if var sk = streak(for: starter.id) {
            if let last = sk.lastFedDate, cal.isDateInYesterday(last) {
                sk.currentCount += 1
            } else if let last = sk.lastFedDate, cal.isDateInToday(last) {
                // already fed today, no change
            } else {
                sk.currentCount = 1
            }
            sk.lastFedDate = .now
        }

        try? ctx.save()
        reload()
        Haptics.success()
    }

    // MARK: - Create / delete starters

    func addStarter(name: String, feedRatio: String = "1:1:1") {
        let ctx = container.mainContext
        let s = StarterModel(name: name, feedRatio: feedRatio)
        ctx.insert(s)
        let sk = FeedStreak(starterId: s.id)
        ctx.insert(sk)
        try? ctx.save()
        reload()
    }

    func deleteStarter(_ starter: StarterModel) {
        let ctx = container.mainContext
        // Remove associated feedings + streak
        feedings.filter { $0.starterId == starter.id }.forEach { ctx.delete($0) }
        if let sk = streak(for: starter.id) { ctx.delete(sk) }
        ctx.delete(starter)
        try? ctx.save()
        reload()
    }

    func deleteAllData() {
        let ctx = container.mainContext
        feedings.forEach { ctx.delete($0) }
        streaks.forEach { ctx.delete($0) }
        starters.forEach { ctx.delete($0) }
        try? ctx.save()
        reload()
    }
}
