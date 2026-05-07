import Combine
import Foundation

final class JournalEntriesStore: ObservableObject {
    @Published private(set) var entries: [JournalCalendarEntry] = []
    @Published private(set) var calmPoints: Int = 0

    private let defaultsKey = "journal_calendar_entries_v1"
    private let calmPointsKey = "calm_points_v1"
    private let defaults = UserDefaults.standard
    private let usePersistentStorage: Bool

    init(usePersistentStorage: Bool = true) {
        self.usePersistentStorage = usePersistentStorage
        if usePersistentStorage {
            load()
            calmPoints = defaults.integer(forKey: calmPointsKey)
        }
    }

    func incrementCalmPoints() {
        calmPoints += 1
        guard usePersistentStorage else { return }
        defaults.set(calmPoints, forKey: calmPointsKey)
    }

    func addEntry(
        kind: CalendarEntryKind,
        dayStart: Date,
        whatHappened: String,
        trigger: String,
        outcomeGain: String,
        outcomeLoss: String
    ) {
        let normalized = Calendar.current.startOfDay(for: dayStart)
        let entry = JournalCalendarEntry(
            id: UUID(),
            dayStart: normalized,
            kind: kind,
            whatHappened: whatHappened,
            trigger: trigger,
            outcomeGain: outcomeGain,
            outcomeLoss: outcomeLoss
        )
        entries.append(entry)
        entries.sort { $0.dayStart > $1.dayStart }
        persistIfNeeded()
    }

    func entries(on day: Date) -> [JournalCalendarEntry] {
        let start = Calendar.current.startOfDay(for: day)
        return entries
            .filter { Calendar.current.isDate($0.dayStart, inSameDayAs: start) }
            .sorted { $0.id.uuidString < $1.id.uuidString }
    }

    func kindsForDots(on day: Date) -> [CalendarEntryKind] {
        let set = Set(entries(on: day).map(\.kind))
        return CalendarEntryKind.allCases.filter { set.contains($0) }.sorted { $0.dotSortIndex < $1.dotSortIndex }
    }

    func clearAllData() {
        entries = []
        calmPoints = 0
        guard usePersistentStorage else { return }
        defaults.removeObject(forKey: defaultsKey)
        defaults.set(0, forKey: calmPointsKey)
    }

    private func persistIfNeeded() {
        guard usePersistentStorage else { return }
        guard let data = try? JSONEncoder().encode(entries) else { return }
        defaults.set(data, forKey: defaultsKey)
    }

    private func load() {
        guard let data = defaults.data(forKey: defaultsKey),
              let decoded = try? JSONDecoder().decode([JournalCalendarEntry].self, from: data)
        else {
            entries = []
            return
        }
        entries = decoded.sorted { $0.dayStart > $1.dayStart }
    }
}
