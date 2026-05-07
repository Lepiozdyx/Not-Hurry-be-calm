import Foundation
import SwiftUI

enum InsightsPeriod: String, CaseIterable {
    case week
    case month

    var title: String {
        switch self {
        case .week: "Week"
        case .month: "Month"
        }
    }
}

struct InsightBarBucket: Identifiable {
    let id: String
    let label: String
    let rush: Int
    let pause: Int
}

struct InsightChartBarRow: Identifiable {
    let bucketLabel: String
    let series: String
    let count: Int

    var id: String { "\(bucketLabel)|\(series)" }
}

struct InsightTriggerSlice: Identifiable {
    let id: String
    let label: String
    let count: Int
    let color: Color
}

enum InsightsAnalytics {
    private static let rushRed = Color(red: 0.92, green: 0.26, blue: 0.35)
    private static let pauseBlue = Color(red: 0.35, green: 0.58, blue: 0.96)

    static func rushColor() -> Color { rushRed }
    static func pauseColor() -> Color { pauseBlue }

    /// Начало первого дня окна и число календарных дней (включительно от start).
    static func window(for period: InsightsPeriod, relativeTo now: Date = Date()) -> (start: Date, dayCount: Int) {
        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: now)
        switch period {
        case .week:
            let start = cal.date(byAdding: .day, value: -6, to: todayStart) ?? todayStart
            return (start, 7)
        case .month:
            let start = cal.date(byAdding: .day, value: -29, to: todayStart) ?? todayStart
            return (start, 30)
        }
    }

    static func entries(in period: InsightsPeriod, from entries: [JournalCalendarEntry], now: Date = Date()) -> [JournalCalendarEntry] {
        let cal = Calendar.current
        let (start, dayCount) = window(for: period, relativeTo: now)
        guard let endExclusive = cal.date(byAdding: .day, value: dayCount, to: start) else { return [] }
        return entries.filter { $0.dayStart >= start && $0.dayStart < endExclusive }
    }

    static func rushCount(in period: InsightsPeriod, entries: [JournalCalendarEntry], now: Date = Date()) -> Int {
        Self.entries(in: period, from: entries, now: now).filter { $0.kind == .rush }.count
    }

    static func pauseCount(in period: InsightsPeriod, entries: [JournalCalendarEntry], now: Date = Date()) -> Int {
        Self.entries(in: period, from: entries, now: now).filter { $0.kind == .pause }.count
    }

    /// Серия дней с активностью (любая запись).
    static func activityStreak(entries: [JournalCalendarEntry], now: Date = Date()) -> Int {
        let cal = Calendar.current
        let activeDays = Set(entries.map { cal.startOfDay(for: $0.dayStart) })
        guard !activeDays.isEmpty else { return 0 }

        var check = cal.startOfDay(for: now)
        if !activeDays.contains(check), let yesterday = cal.date(byAdding: .day, value: -1, to: check) {
            check = yesterday
        }
        guard activeDays.contains(check) else { return 0 }

        var streak = 0
        while activeDays.contains(check) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: check) else { break }
            check = prev
        }
        return streak
    }

    static func barBuckets(for period: InsightsPeriod, entries: [JournalCalendarEntry], now: Date = Date()) -> [InsightBarBucket] {
        let cal = Calendar.current
        let filtered = Self.entries(in: period, from: entries, now: now)

        switch period {
        case .week:
            let (start, dayCount) = window(for: period, relativeTo: now)
            return (0 ..< dayCount).compactMap { offset -> InsightBarBucket? in
                guard let day = cal.date(byAdding: .day, value: offset, to: start) else { return nil }
                let label = shortWeekdayLabel(day)
                let rush = filtered.filter { cal.isDate($0.dayStart, inSameDayAs: day) && $0.kind == .rush }.count
                let pause = filtered.filter { cal.isDate($0.dayStart, inSameDayAs: day) && $0.kind == .pause }.count
                let id = ISO8601DateFormatter().string(from: day)
                return InsightBarBucket(id: id, label: label, rush: rush, pause: pause)
            }

        case .month:
            let (start, dayCount) = window(for: period, relativeTo: now)
            let chunkCount = 4
            let baseLen = dayCount / chunkCount
            let remainder = dayCount % chunkCount
            var buckets: [InsightBarBucket] = []
            var cursor = start
            for idx in 0 ..< chunkCount {
                let len = baseLen + (idx < remainder ? 1 : 0)
                guard len > 0, let chunkEnd = cal.date(byAdding: .day, value: len - 1, to: cursor) else { break }
                let rush = filtered.filter { e in
                    e.kind == .rush && e.dayStart >= cursor && e.dayStart <= chunkEnd
                }.count
                let pause = filtered.filter { e in
                    e.kind == .pause && e.dayStart >= cursor && e.dayStart <= chunkEnd
                }.count
                let label = "\(idx + 1)"
                buckets.append(InsightBarBucket(id: "m\(idx)", label: label, rush: rush, pause: pause))
                guard let next = cal.date(byAdding: .day, value: len, to: cursor) else { break }
                cursor = next
            }
            return buckets
        }
    }

    static func chartBarRows(from buckets: [InsightBarBucket]) -> [InsightChartBarRow] {
        buckets.flatMap { b in
            [
                InsightChartBarRow(bucketLabel: b.label, series: "Rush", count: b.rush),
                InsightChartBarRow(bucketLabel: b.label, series: "Pause", count: b.pause),
            ]
        }
    }

    static func triggerSlices(for period: InsightsPeriod, entries: [JournalCalendarEntry], now: Date = Date()) -> [InsightTriggerSlice] {
        let rushTriggers = Self.entries(in: period, from: entries, now: now)
            .filter { $0.kind == .rush }

        var counts: [String: Int] = [:]
        for e in rushTriggers {
            let key = e.trigger.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !key.isEmpty else { continue }
            counts[key, default: 0] += 1
        }

        return counts.keys.sorted().compactMap { key in
            guard let c = counts[key], c > 0 else { return nil }
            return InsightTriggerSlice(id: key, label: triggerDisplayLabel(key), count: c, color: triggerColor(key))
        }
        .sorted { $0.count > $1.count }
    }

    static func triggerDisplayLabel(_ stored: String) -> String {
        stored == "Anxiety" ? "Stress" : stored
    }

    static func triggerColor(_ stored: String) -> Color {
        switch stored {
        case "Deadline":
            return Color(red: 1, green: 0.88, blue: 0.35)
        case "Habit":
            return Color(red: 1, green: 0.55, blue: 0.2)
        case "Pressure":
            return Color(red: 0.32, green: 0.14, blue: 0.42)
        case "Anxiety", "Stress":
            return Color(red: 0.72, green: 0.62, blue: 0.92)
        case "Fear":
            return Color(red: 0.52, green: 0.38, blue: 0.78)
        default:
            return Color.white.opacity(0.45)
        }
    }

    private static func shortWeekdayLabel(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale.autoupdatingCurrent
        f.setLocalizedDateFormatFromTemplate("EEE")
        return f.string(from: date)
    }

}
